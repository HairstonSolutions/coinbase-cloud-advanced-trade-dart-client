#!/usr/bin/env python3
"""Fetch and summarize the live Coinbase Advanced Trade OpenAPI spec & docs index.

Outputs compact, deterministic per-area Markdown and JSON inventories into a
temporary directory (default: /tmp/coinbase-api-audit) so an auditing agent can
diff every endpoint, query parameter, request/response field, nested object,
and enum against the Dart client without loading 11k+ lines of raw YAML.

Requires only Python 3 stdlib; parses YAML via PyYAML if installed, else
`ruby --disable-gems -ryaml -rjson`, else `yq`.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

SPEC_URL = (
    "https://docs.cdp.coinbase.com/api-reference/"
    "advanced-trade-api/rest-api/advanced-trade-spec.yaml"
)
DOCS_INDEX_URL = (
    "https://docs.cdp.coinbase.com/_llms/api-reference/"
    "coinbase-advanced-trade-api.txt"
)
HTTP_METHODS = ("get", "post", "put", "patch", "delete", "head", "options")


def slugify(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", name.strip().lower()).strip("_") or "untagged"


def short_ref_name(ref: str) -> str:
    name = ref.rsplit("/", 1)[-1]
    if "." in name:
        return name.rsplit(".", 1)[-1]
    return name


def fetch_url(url: str, timeout: int = 30) -> tuple[bytes, dict[str, str]]:
    req = urllib.request.Request(
        url,
        headers={
            "User-Agent": "coinbase-cloud-advanced-trade-dart-client-audit/1.0",
            "Accept": "*/*",
        },
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        headers = {k.lower(): v for k, v in resp.headers.items()}
        return resp.read(), headers


def load_yaml_file(path: Path) -> dict[str, Any]:
    """Parse YAML using PyYAML, ruby stdlib YAML, or yq."""
    try:
        import yaml  # type: ignore

        with path.open("r", encoding="utf-8") as fh:
            data = yaml.safe_load(fh)
        if not isinstance(data, dict):
            raise RuntimeError("Parsed OpenAPI spec is not a YAML mapping.")
        return data
    except ImportError:
        pass

    ruby = shutil.which("ruby")
    if ruby:
        cmd = [
            ruby,
            "--disable-gems",
            "-ryaml",
            "-rjson",
            "-e",
            "puts JSON.generate(YAML.safe_load(File.read(ARGV[0])))",
            str(path),
        ]
        res = subprocess.run(cmd, capture_output=True, text=True, check=False)
        if res.returncode == 0 and res.stdout.strip():
            data = json.loads(res.stdout)
            if isinstance(data, dict):
                return data
        else:
            sys.stderr.write(
                f"Warning: ruby YAML parser failed (exit {res.returncode}): {res.stderr}\n"
            )

    yq = shutil.which("yq")
    if yq:
        res = subprocess.run(
            [yq, "-o=json", ".", str(path)],
            capture_output=True,
            text=True,
            check=False,
        )
        if res.returncode == 0 and res.stdout.strip():
            data = json.loads(res.stdout)
            if isinstance(data, dict):
                return data

    raise RuntimeError(
        "Unable to parse YAML: install PyYAML (`pip install pyyaml`), "
        "ensure `ruby` is on PATH, or install `yq`."
    )


def resolve_ref(spec: dict[str, Any], ref: str) -> dict[str, Any] | None:
    if not ref.startswith("#/"):
        return None
    node: Any = spec
    for part in ref[2:].split("/"):
        part = part.replace("~1", "/").replace("~0", "~")
        if isinstance(node, dict) and part in node:
            node = node[part]
        else:
            return None
    return node if isinstance(node, dict) else None


def normalize_type(schema: dict[str, Any]) -> str:
    raw_type = schema.get("type")
    if isinstance(raw_type, list):
        return " | ".join(str(t) for t in raw_type)
    if isinstance(raw_type, str):
        return raw_type
    if "properties" in schema:
        return "object"
    if "items" in schema:
        return "array"
    if "enum" in schema:
        return "enum"
    return "any"


def clean_one_line(text: str | None, max_len: int = 160) -> str:
    if not text:
        return ""
    flat = re.sub(r"\s+", " ", text).strip()
    if len(flat) > max_len:
        return flat[: max_len - 1].rstrip() + "…"
    return flat


def unwrap_single_allof_ref(schema: dict[str, Any]) -> str | None:
    """Return the $ref if schema is a direct $ref or a single-item allOf $ref wrapper."""
    if "$ref" in schema and isinstance(schema["$ref"], str):
        return schema["$ref"]
    all_of = schema.get("allOf")
    if (
        isinstance(all_of, list)
        and len(all_of) == 1
        and isinstance(all_of[0], dict)
        and isinstance(all_of[0].get("$ref"), str)
    ):
        return all_of[0]["$ref"]
    return None


def describe_schema_summary(
    spec: dict[str, Any], schema: dict[str, Any]
) -> str:
    ref = unwrap_single_allof_ref(schema)
    if ref:
        target = resolve_ref(spec, ref)
        short = short_ref_name(ref)
        if target and "enum" in target:
            vals = ", ".join(f"`{v}`" for v in target["enum"])
            return f"enum `{short}` ({vals})"
        if target and "properties" not in target and target.get("type"):
            return f"{normalize_type(target)} (`{short}`)"
        return f"object `{short}`"

    t = normalize_type(schema)
    fmt = schema.get("format")
    if t == "array":
        items = schema.get("items")
        if isinstance(items, dict):
            return f"array<{describe_schema_summary(spec, items)}>"
        return "array<any>"
    if "enum" in schema:
        vals = ", ".join(f"`{v}`" for v in schema["enum"])
        return f"{t} enum ({vals})"
    if fmt:
        return f"{t} ({fmt})"
    return t


def _has_complex_structure(schema: dict[str, Any]) -> bool:
    return bool(
        schema.get("properties")
        or schema.get("oneOf")
        or schema.get("anyOf")
        or schema.get("allOf")
    )


def render_schema_lines(
    spec: dict[str, Any],
    schema: dict[str, Any],
    indent: int = 0,
    stack: tuple[str, ...] = (),
    seen_refs: set[str] | None = None,
    max_depth: int = 8,
) -> list[str]:
    """Recursively render an OpenAPI schema to compact indented markdown lines."""
    lines: list[str] = []
    pad = "  " * indent

    if indent > max_depth:
        lines.append(f"{pad}- *(max depth reached)*")
        return lines

    top_ref = unwrap_single_allof_ref(schema)
    if top_ref:
        short = short_ref_name(top_ref)
        if top_ref in stack:
            lines.append(f"{pad}- *(recursive ref `{short}`)*")
            return lines
        target = resolve_ref(spec, top_ref)
        if target is None:
            lines.append(f"{pad}- *(unresolved ref `{top_ref}`)*")
            return lines
        if seen_refs is not None and _has_complex_structure(target):
            if top_ref in seen_refs:
                lines.append(f"{pad}- *(see object `{short}` expanded above)*")
                return lines
            seen_refs.add(top_ref)
        return render_schema_lines(
            spec,
            target,
            indent=indent,
            stack=stack + (top_ref,),
            seen_refs=seen_refs,
            max_depth=max_depth,
        )

    for comb in ("allOf", "oneOf", "anyOf"):
        if comb in schema and isinstance(schema[comb], list):
            lines.append(f"{pad}- **{comb}:**")
            for idx, sub in enumerate(schema[comb], start=1):
                if isinstance(sub, dict):
                    sub_ref = unwrap_single_allof_ref(sub)
                    label = (
                        f"`{short_ref_name(sub_ref)}`"
                        if sub_ref
                        else f"option {idx} ({normalize_type(sub)})"
                    )
                    lines.append(f"{pad}  - {label}:")
                    lines.extend(
                        render_schema_lines(
                            spec,
                            sub,
                            indent=indent + 2,
                            stack=stack,
                            seen_refs=seen_refs,
                            max_depth=max_depth,
                        )
                    )

    props = schema.get("properties")
    required = set(schema.get("required") or [])
    if isinstance(props, dict) and props:
        for prop_name, prop_schema in props.items():
            if not isinstance(prop_schema, dict):
                continue
            flags: list[str] = []
            if prop_name in required:
                flags.append("required")
            if prop_schema.get("deprecated"):
                flags.append("DEPRECATED")
            if prop_schema.get("nullable"):
                flags.append("nullable")
            flag_str = f" [{', '.join(flags)}]" if flags else ""

            summary = describe_schema_summary(spec, prop_schema)
            desc = clean_one_line(prop_schema.get("description"), max_len=140)
            desc_str = f" — {desc}" if desc else ""
            lines.append(f"{pad}- `{prop_name}`: {summary}{flag_str}{desc_str}")

            # Recurse into nested object or array of objects
            nested_target: dict[str, Any] | None = None
            nested_stack = stack
            prop_ref = unwrap_single_allof_ref(prop_schema)
            if prop_ref:
                resolved = resolve_ref(spec, prop_ref)
                if resolved and _has_complex_structure(resolved):
                    short = short_ref_name(prop_ref)
                    if prop_ref in stack:
                        lines.append(f"{pad}  - *(recursive ref `{short}`)*")
                    elif seen_refs is not None and prop_ref in seen_refs:
                        lines.append(
                            f"{pad}  - *(see object `{short}` expanded above)*"
                        )
                    else:
                        if seen_refs is not None:
                            seen_refs.add(prop_ref)
                        nested_target = resolved
                        nested_stack = stack + (prop_ref,)
            elif _has_complex_structure(prop_schema):
                nested_target = prop_schema
            elif prop_schema.get("type") == "array" and isinstance(
                prop_schema.get("items"), dict
            ):
                items = prop_schema["items"]
                item_ref = unwrap_single_allof_ref(items)
                if item_ref:
                    resolved = resolve_ref(spec, item_ref)
                    if resolved and _has_complex_structure(resolved):
                        short = short_ref_name(item_ref)
                        if item_ref in stack:
                            lines.append(
                                f"{pad}  - *(recursive item ref `{short}`)*"
                            )
                        elif seen_refs is not None and item_ref in seen_refs:
                            lines.append(
                                f"{pad}  - *(see object `{short}` expanded above)*"
                            )
                        else:
                            if seen_refs is not None:
                                seen_refs.add(item_ref)
                            nested_target = resolved
                            nested_stack = stack + (item_ref,)
                elif _has_complex_structure(items):
                    nested_target = items

            if nested_target is not None:
                lines.extend(
                    render_schema_lines(
                        spec,
                        nested_target,
                        indent=indent + 1,
                        stack=nested_stack,
                        seen_refs=seen_refs,
                        max_depth=max_depth,
                    )
                )

    addl = schema.get("additionalProperties")
    if isinstance(addl, dict):
        lines.append(
            f"{pad}- *(additionalProperties)*: {describe_schema_summary(spec, addl)}"
        )

    if not lines:
        if "enum" in schema:
            vals = ", ".join(f"`{v}`" for v in schema["enum"])
            lines.append(f"{pad}- enum: {vals}")
        else:
            lines.append(f"{pad}- {describe_schema_summary(spec, schema)}")

    return lines


def collect_all_enums(spec: dict[str, Any]) -> dict[str, dict[str, Any]]:
    """Collect every named schema enum and inline parameter/property enum."""
    enums: dict[str, dict[str, Any]] = {}

    schemas = spec.get("components", {}).get("schemas", {})
    if isinstance(schemas, dict):
        for full_name, schema in sorted(schemas.items()):
            if not isinstance(schema, dict):
                continue
            if "enum" in schema and isinstance(schema["enum"], list):
                enums[full_name] = {
                    "short_name": short_ref_name(full_name),
                    "source": f"components.schemas.{full_name}",
                    "values": list(schema["enum"]),
                    "description": clean_one_line(schema.get("description")),
                }
            # Also scan nested inline enums inside schema properties
            _scan_inline_enums(schema, f"components.schemas.{full_name}", enums)

    for path, path_item in sorted((spec.get("paths") or {}).items()):
        if not isinstance(path_item, dict):
            continue
        for method in HTTP_METHODS:
            op = path_item.get(method)
            if not isinstance(op, dict):
                continue
            op_label = f"{method.upper()} {path}"
            for param in op.get("parameters") or []:
                if not isinstance(param, dict):
                    continue
                p_schema = param.get("schema")
                if isinstance(p_schema, dict):
                    _scan_inline_enums(
                        p_schema,
                        f"{op_label} param:{param.get('name')}",
                        enums,
                    )
            req_body = op.get("requestBody")
            if isinstance(req_body, dict):
                for media in (req_body.get("content") or {}).values():
                    if isinstance(media, dict) and isinstance(media.get("schema"), dict):
                        _scan_inline_enums(
                            media["schema"], f"{op_label} requestBody", enums
                        )

    return enums


def _scan_inline_enums(
    node: dict[str, Any], loc: str, out: dict[str, dict[str, Any]]
) -> None:
    if "enum" in node and isinstance(node["enum"], list):
        if loc not in out:
            out[loc] = {
                "short_name": loc.rsplit(".", 1)[-1],
                "source": loc,
                "values": list(node["enum"]),
                "description": clean_one_line(node.get("description")),
            }
    if isinstance(node.get("items"), dict):
        _scan_inline_enums(node["items"], f"{loc}[]", out)
    props = node.get("properties")
    if isinstance(props, dict):
        for pname, pval in props.items():
            if isinstance(pval, dict):
                _scan_inline_enums(pval, f"{loc}.{pname}", out)


def parse_docs_index_rest_urls(index_text: str) -> list[dict[str, str]]:
    """Extract REST API reference links from Coinbase's llms index file."""
    results: list[dict[str, str]] = []
    current_section = ""
    current_subsection = ""
    link_re = re.compile(r"^- \[([^\]]+)\]\((https://[^\)]+)\)(?::\s*(.*))?$")

    for raw_line in index_text.splitlines():
        line = raw_line.strip()
        if line.startswith("### "):
            current_section = line[4:].strip()
            current_subsection = ""
        elif line.startswith("#### "):
            current_subsection = line[5:].strip()
        else:
            m = link_re.match(line)
            if m and "/api-reference/advanced-trade-api/rest-api/" in m.group(2):
                results.append(
                    {
                        "section": current_section,
                        "area": current_subsection,
                        "title": m.group(1),
                        "md_url": m.group(2),
                        "web_url": re.sub(r"\.md$", "", m.group(2)),
                        "summary": (m.group(3) or "").strip(),
                    }
                )
    return results


def check_repo_doc_urls(repo_root: Path) -> list[dict[str, Any]]:
    """Find docs.cdp.coinbase.com URLs in lib/ and TODO.md and check HTTP status."""
    url_re = re.compile(r"https://docs\.(?:cdp|cloud)\.coinbase\.com/[^\s\)\]`\"'>]+")
    found: dict[str, list[str]] = {}

    scan_paths: list[Path] = []
    lib_dir = repo_root / "lib"
    if lib_dir.is_dir():
        scan_paths.extend(sorted(lib_dir.rglob("*.dart")))
    todo_file = repo_root / "TODO.md"
    if todo_file.is_file():
        scan_paths.append(todo_file)

    for fpath in scan_paths:
        rel = str(fpath.relative_to(repo_root))
        for lineno, line in enumerate(
            fpath.read_text(encoding="utf-8", errors="replace").splitlines(), start=1
        ):
            for match in url_re.finditer(line):
                url = match.group(0).rstrip(".,;:")
                found.setdefault(url, []).append(f"{rel}:{lineno}")

    results: list[dict[str, Any]] = []
    for url, refs in sorted(found.items()):
        status: int | str
        final_url = url
        try:
            req = urllib.request.Request(
                url,
                method="HEAD",
                headers={"User-Agent": "coinbase-dart-audit/1.0"},
            )
            with urllib.request.urlopen(req, timeout=15) as resp:
                status = resp.status
                final_url = resp.geturl()
        except urllib.error.HTTPError as exc:
            status = exc.code
        except Exception as exc:  # noqa: BLE001
            status = f"error: {exc}"
        results.append(
            {
                "url": url,
                "status": status,
                "final_url": final_url,
                "references": refs,
            }
        )
    return results


def render_operation_markdown(
    spec: dict[str, Any],
    method: str,
    path: str,
    op: dict[str, Any],
    seen_refs: set[str],
) -> str:
    lines: list[str] = []
    dep = " **(DEPRECATED)**" if op.get("deprecated") else ""
    lines.append(f"## `{method.upper()} {path}` — {op.get('summary', '')}{dep}")
    lines.append("")
    if op.get("operationId"):
        lines.append(f"- **operationId:** `{op['operationId']}`")
    if op.get("tags"):
        lines.append(f"- **tags:** {', '.join(op['tags'])}")
    if op.get("description"):
        lines.append(f"- **description:** {clean_one_line(op['description'], max_len=400)}")
    lines.append("")

    params = op.get("parameters") or []
    if params:
        lines.append("### Parameters")
        lines.append("")
        for param in params:
            if not isinstance(param, dict):
                continue
            if "$ref" in param:
                resolved = resolve_ref(spec, param["$ref"])
                if resolved:
                    param = resolved
            pname = param.get("name", "")
            pin = param.get("in", "")
            flags: list[str] = [pin]
            if param.get("required"):
                flags.append("required")
            if param.get("deprecated"):
                flags.append("DEPRECATED")
            if "explode" in param:
                flags.append(f"explode={str(param['explode']).lower()}")
            p_schema = param.get("schema") if isinstance(param.get("schema"), dict) else {}
            if "default" in p_schema:
                flags.append(f"default={p_schema['default']!r}")
            summary = describe_schema_summary(spec, p_schema) if p_schema else "any"
            desc = clean_one_line(param.get("description"), max_len=200)
            desc_str = f" — {desc}" if desc else ""
            lines.append(f"- `{pname}` ({', '.join(flags)}): {summary}{desc_str}")
        lines.append("")

    req_body = op.get("requestBody")
    if isinstance(req_body, dict):
        content = req_body.get("content") or {}
        app_json = content.get("application/json")
        if isinstance(app_json, dict) and isinstance(app_json.get("schema"), dict):
            lines.append("### Request Body (`application/json`)")
            lines.append("")
            lines.extend(
                render_schema_lines(spec, app_json["schema"], seen_refs=seen_refs)
            )
            lines.append("")

    responses = op.get("responses") or {}
    ok_resp = responses.get("200") or responses.get(200)
    if isinstance(ok_resp, dict):
        content = ok_resp.get("content") or {}
        app_json = content.get("application/json")
        if isinstance(app_json, dict) and isinstance(app_json.get("schema"), dict):
            lines.append("### Response `200` (`application/json`)")
            lines.append("")
            lines.extend(
                render_schema_lines(spec, app_json["schema"], seen_refs=seen_refs)
            )
            lines.append("")

    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Fetch and unpack Coinbase Advanced Trade API docs for auditing."
    )
    parser.add_argument(
        "--out-dir",
        default="/tmp/coinbase-api-audit",
        help="Output directory for generated audit files (default: /tmp/coinbase-api-audit)",
    )
    parser.add_argument(
        "--area",
        default=None,
        help="Optional single area slug to generate (e.g. orders, products, accounts)",
    )
    parser.add_argument(
        "--spec-file",
        default=None,
        help="Optional path to an already-downloaded advanced-trade-spec.yaml",
    )
    parser.add_argument(
        "--check-doc-urls",
        action="store_true",
        help="Also verify HTTP status of docs.cdp.coinbase.com links in lib/ and TODO.md",
    )
    parser.add_argument(
        "--repo-root",
        default=".",
        help="Repository root used with --check-doc-urls (default: current directory)",
    )
    args = parser.parse_args()

    out_dir = Path(args.out_dir).resolve()
    by_area_dir = out_dir / "by_area"
    by_area_dir.mkdir(parents=True, exist_ok=True)

    spec_headers: dict[str, str] = {}
    spec_path = out_dir / "advanced-trade-spec.yaml"
    if args.spec_file:
        src = Path(args.spec_file).resolve()
        if src != spec_path:
            shutil.copyfile(src, spec_path)
    else:
        raw_spec, spec_headers = fetch_url(SPEC_URL)
        spec_path.write_bytes(raw_spec)

    docs_rest_urls: list[dict[str, str]] = []
    docs_index_path = out_dir / "docs_index.txt"
    try:
        raw_index, _ = fetch_url(DOCS_INDEX_URL)
        index_text = raw_index.decode("utf-8", errors="replace")
        docs_index_path.write_text(index_text, encoding="utf-8")
        docs_rest_urls = parse_docs_index_rest_urls(index_text)
        (out_dir / "docs_rest_urls.json").write_text(
            json.dumps(docs_rest_urls, indent=2) + "\n", encoding="utf-8"
        )
    except Exception as exc:  # noqa: BLE001
        sys.stderr.write(f"Warning: could not fetch docs index ({DOCS_INDEX_URL}): {exc}\n")

    spec = load_yaml_file(spec_path)
    paths = spec.get("paths") or {}
    schemas = (spec.get("components") or {}).get("schemas") or {}

    # Group operations by tag slug
    by_area: dict[str, list[tuple[str, str, str, dict[str, Any]]]] = {}
    endpoint_rows: list[dict[str, Any]] = []

    for path, path_item in sorted(paths.items()):
        if not isinstance(path_item, dict):
            continue
        for method in HTTP_METHODS:
            op = path_item.get(method)
            if not isinstance(op, dict):
                continue
            tags = op.get("tags") or ["Untagged"]
            primary_tag = str(tags[0])
            area_slug = slugify(primary_tag)
            by_area.setdefault(area_slug, []).append((primary_tag, method, path, op))
            endpoint_rows.append(
                {
                    "method": method.upper(),
                    "path": path,
                    "tag": primary_tag,
                    "area": area_slug,
                    "operationId": op.get("operationId", ""),
                    "summary": op.get("summary", ""),
                    "deprecated": bool(op.get("deprecated", False)),
                    "param_names": [
                        p.get("name")
                        for p in (op.get("parameters") or [])
                        if isinstance(p, dict) and p.get("name")
                    ],
                }
            )

    # Write endpoints.json & endpoints.md
    (out_dir / "endpoints.json").write_text(
        json.dumps(endpoint_rows, indent=2) + "\n", encoding="utf-8"
    )
    ep_md = [
        "# Coinbase Advanced Trade REST Endpoints (Live OpenAPI Spec)",
        "",
        f"- **Spec URL:** {SPEC_URL}",
        f"- **OpenAPI:** `{spec.get('openapi', 'unknown')}`",
        f"- **Total operations:** {len(endpoint_rows)} across {len(paths)} paths",
        "",
        "| Area | Method | Path | Summary | Deprecated | Params |",
        "| :--- | :--- | :--- | :--- | :--- | :--- |",
    ]
    for row in endpoint_rows:
        dep_cell = "YES" if row["deprecated"] else ""
        params_cell = ", ".join(f"`{p}`" for p in row["param_names"])
        ep_md.append(
            f"| `{row['area']}` | `{row['method']}` | `{row['path']}` | "
            f"{row['summary']} | {dep_cell} | {params_cell} |"
        )
    if docs_rest_urls:
        ep_md.extend(
            [
                "",
                "## Live Mintlify REST Reference Pages (`docs_index.txt`)",
                "",
                "| Area | Title | Reference URL |",
                "| :--- | :--- | :--- |",
            ]
        )
        for item in docs_rest_urls:
            ep_md.append(
                f"| {item['area']} | {item['title']} | {item['web_url']} |"
            )
    (out_dir / "endpoints.md").write_text("\n".join(ep_md) + "\n", encoding="utf-8")

    # Write enums.json & enums.md
    all_enums = collect_all_enums(spec)
    (out_dir / "enums.json").write_text(
        json.dumps(all_enums, indent=2) + "\n", encoding="utf-8"
    )
    enum_md = [
        "# Coinbase Advanced Trade API Enums (Live OpenAPI Spec)",
        "",
        f"Total enum definitions found: {len(all_enums)}",
        "",
    ]
    for key, info in sorted(all_enums.items(), key=lambda kv: kv[1]["short_name"].lower()):
        vals = ", ".join(f"`{v}`" for v in info["values"])
        enum_md.append(f"- **{info['short_name']}** (`{info['source']}`): {vals}")
    (out_dir / "enums.md").write_text("\n".join(enum_md) + "\n", encoding="utf-8")

    # Write per-area markdown dumps
    generated_areas: list[str] = []
    target_area = slugify(args.area) if args.area else None
    for area_slug, ops in sorted(by_area.items()):
        if target_area and area_slug != target_area:
            continue
        area_title = ops[0][0]
        chunks = [
            f"# Coinbase Advanced Trade API — Area: {area_title}",
            "",
            f"Operations in this area: {len(ops)}",
            "",
        ]
        seen_refs: set[str] = set()
        for _, method, path, op in ops:
            chunks.append(render_operation_markdown(spec, method, path, op, seen_refs))
        (by_area_dir / f"{area_slug}.md").write_text(
            "\n".join(chunks).rstrip() + "\n", encoding="utf-8"
        )
        generated_areas.append(area_slug)

    doc_url_results: list[dict[str, Any]] | None = None
    if args.check_doc_urls:
        doc_url_results = check_repo_doc_urls(Path(args.repo_root).resolve())
        (out_dir / "doc_url_check.json").write_text(
            json.dumps(doc_url_results, indent=2) + "\n", encoding="utf-8"
        )

    metadata = {
        "fetched_at_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "spec_url": SPEC_URL,
        "docs_index_url": DOCS_INDEX_URL,
        "spec_last_modified": spec_headers.get("last-modified"),
        "spec_etag": spec_headers.get("etag"),
        "openapi_version": spec.get("openapi"),
        "path_count": len(paths),
        "operation_count": len(endpoint_rows),
        "schema_count": len(schemas),
        "enum_count": len(all_enums),
        "docs_rest_page_count": len(docs_rest_urls),
        "areas": generated_areas,
        "out_dir": str(out_dir),
    }
    (out_dir / "metadata.json").write_text(
        json.dumps(metadata, indent=2) + "\n", encoding="utf-8"
    )

    print(json.dumps(metadata, indent=2))
    if doc_url_results is not None:
        broken = [r for r in doc_url_results if r["status"] != 200]
        print(
            f"\nDoc URL check: {len(doc_url_results)} unique URLs checked, "
            f"{len(broken)} non-200."
        )
        for item in broken:
            print(f"  [{item['status']}] {item['url']} ({', '.join(item['references'])})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
