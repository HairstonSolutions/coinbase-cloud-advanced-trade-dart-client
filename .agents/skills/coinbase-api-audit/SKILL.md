---
name: coinbase-api-audit
description: >-
  Runs a full drift audit of the Dart client codebase against the live Coinbase
  Advanced Trade API documentation (OpenAPI 3.1 spec and per-endpoint reference
  pages) and opens deduplicated GitHub issues for confirmed drift. Use when the
  user asks to audit the codebase against Coinbase docs, check for API drift,
  compare REST endpoints/models/enums/parameters against the Coinbase Advanced
  Trade API reference, or run `/coinbase-api-audit`.
---

# Coinbase Advanced Trade API Drift Audit (`/coinbase-api-audit`)

Audit the `coinbase_cloud_advanced_trade_client` codebase against the live
Coinbase Advanced Trade API documentation and open GitHub issues for any
confirmed drift that is not already tracked.

## Guardrails

- **Read-only against Coinbase accounts (`AGENTS.md`):** Never place, edit, or
  cancel orders, move funds, or mutate live Coinbase account state during an
  audit. This workflow inspects documentation and source code only.
- **No unsolicited code edits:** Do not modify Dart source files during an audit
  unless the user explicitly asks you to fix drift too.
- **Keep temporary artifacts out of the repo:** Write downloaded specs,
  summaries, and issue body drafts to `/tmp/coinbase-api-audit/` (never inside
  the repository working tree).
- **Respect optional user scope:** Default to a **full audit** and **opening
  deduplicated issues**. If the user asks for a single area (e.g. "audit orders
  only") or a dry run (e.g. "report only, don't open issues"), honor that scope.

---

## Step 1: Fetch Live Coinbase Docs & Existing GitHub State

1. Run the helper script to download the live OpenAPI 3.1 spec
   (`advanced-trade-spec.yaml`), the live Mintlify REST reference index
   (`coinbase-advanced-trade-api.txt`), generate per-area summaries, and verify
   all `docs.cdp.coinbase.com` links in `lib/` and `TODO.md`:

   ```shell
   python3 .agents/skills/coinbase-api-audit/scripts/fetch_coinbase_spec.py \
     --check-doc-urls \
     --out-dir /tmp/coinbase-api-audit
   ```

   Pass `--area <slug>` only if the user requested a single-area audit.
   Verify the command prints JSON metadata with non-zero `operation_count` and
   `areas` populated, and creates:
   - `/tmp/coinbase-api-audit/endpoints.md` (all REST operations + live doc URLs)
   - `/tmp/coinbase-api-audit/enums.md` (all spec enums and wire values)
   - `/tmp/coinbase-api-audit/by_area/<area>.md` (expanded per-area request/response schemas)
   - `/tmp/coinbase-api-audit/doc_url_check.json` (HTTP status of every doc link in `lib/` and `TODO.md`)

2. Snapshot the current repository and GitHub state so deduplication is exact:

   ```shell
   git rev-parse --short HEAD
   gh issue list --state open --limit 200 --json number,title,body,labels,url
   gh pr list --state open --limit 100 --json number,title,body,url
   ```

---

## Step 2: Audit Every Area & Cross-Cutting Surface

Read [audit_checklist.md](./references/audit_checklist.md) for the complete
area-to-file mapping, all 9 drift categories, and false-positive filters.

Work through every implemented area systematically (you may delegate per-area
read-only comparisons to parallel subagents and then verify their findings):

1. **Accounts** (`by_area/accounts.md` ↔ `lib/src/rest/accounts.dart`, `account.dart`)
2. **Orders & Fills** (`by_area/orders.md` ↔ `lib/src/rest/orders/`, `lib/src/models/orders/`, `cancel_orders.dart`, `fill.dart`)
3. **Products & Public Market Data** (`by_area/products.md`, `by_area/public.md` ↔ `lib/src/rest/products/`, `lib/src/rest/public/`, `product.dart`, `lib/src/models/products/`, `product_book.dart`, `candle.dart`, `trade.dart`, `ticker.dart`, `server_time.dart`)
4. **Portfolios** (`by_area/portfolios.md` ↔ `lib/src/rest/portfolios.dart`, `portfolio.dart`, `portfolio_breakdown.dart`)
5. **Fees** (`by_area/fees.md` ↔ `lib/src/rest/fees.dart`, `transaction_summary.dart`, `fee_tier.dart`, `goods_and_services_tax.dart`, `volume_breakdown.dart`)
6. **Payment Methods** (`by_area/payment_methods.md` ↔ `lib/src/rest/payment_methods.dart`, `payment_method.dart`)
7. **Data API** (`by_area/data_api.md` ↔ `lib/src/rest/data.dart`, `key_permissions.dart`)
8. **Endpoint Coverage & Deprecations** (`endpoints.md` + `docs_rest_urls.json` ↔ `lib/src/rest/` + `TODO.md`):
   - Flag any **new** Coinbase REST endpoints not implemented and not tracked in `TODO.md`.
   - Flag any **deprecated/removed** endpoints (e.g. INTX / Perpetuals) that lack deprecation notes or still appear active.
   - Note already-tracked unimplemented areas (`Convert`, `US Derivatives / Futures`) in the final report without spamming individual issues unless requested.
9. **Cross-Cutting Checks:**
   - **Enums:** Cross-check `enums.md` against all enums under `lib/src/models/` (missing values, wrong wire strings, null/unknown fallback in `fromCB(String?)`, raw `String` fields that should be enums).
   - **Money & Types:** Verify all price/size/balance/fee/rate/increment/total/percentage/leverage fields and parameters are `Decimal`, timestamps are `DateTime?`, and counts are `int?`.
   - **Nested objects:** Verify documented nested objects are modeled as classes rather than dropped or left as `Map<String, dynamic>`.
   - **Query param serialization:** Verify `explode: true` array parameters are sent as repeated query params rather than comma-joined strings.
   - **Pagination & HTTP conventions:** Verify `has_next` / `cursor` pagination, `CoinbaseHttpOptions options` forwarding, and `404` -> `null` on nullable getters.
   - **Auth & transport:** Check `lib/src/services/signature.dart`, `credential.dart`, and `network.dart` against current Coinbase CDP auth docs.
   - **Exports:** Verify all public REST functions, models, and enums are exported from `lib/advanced_trade.dart` (and models/enums from `lib/models.dart`).
   - **Doc URLs:** Inspect `/tmp/coinbase-api-audit/doc_url_check.json` for any non-200 links.

---

## Step 3: Verify Each Finding Against Per-Endpoint Live Docs

Before filing any issue, double-check each candidate finding:

1. Fetch the live per-endpoint Markdown page directly from Coinbase (append `.md`
   to the web reference URL from `endpoints.md`), for example:

   ```shell
   curl -s https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/orders/list-orders.md
   ```

   Mintlify `.md` pages include prose notes (e.g. Equities notes, deprecation
   notices) and may be fresher than `advanced-trade-spec.yaml`.
2. Re-read the exact lines in `lib/` (and check `CHANGELOG.md` `# latest`) to
   confirm the drift actually exists on the current commit.
3. Apply the false-positive filters in
   [audit_checklist.md](./references/audit_checklist.md). Drop anything that is
   intentional Dart ergonomics or already handled.

---

## Step 4: Deduplicate & Open GitHub Issues

Read [issue_template.md](./references/issue_template.md) for grouping rules,
deduplication commands, and the standard issue body format.

For each confirmed, logically grouped drift item:

1. Check the open issues and open PRs fetched in Step 1, **and** search closed
   issues for matching keywords:

   ```shell
   gh issue list --state closed --search "<symbol or endpoint>" --limit 20 --json number,title,state,url
   ```

2. Decide the action:
   - **Already covered by an open issue or open PR:** Do **not** open a new
     issue. Record the existing `#NNN` link for the report.
   - **Not yet tracked** (and not in dry-run mode):
     1. Write the issue body using the template in
        [issue_template.md](./references/issue_template.md) to
        `/tmp/coinbase-api-audit/issue_<slug>.md`.
     2. Create the issue:

        ```shell
        gh issue create \
          --title "<concise, specific title>" \
          --body-file /tmp/coinbase-api-audit/issue_<slug>.md
        ```

     3. Verify `gh issue create` succeeded and record the returned issue URL.

---

## Step 5: Report the Audit Results

Present a concise, structured summary to the user:

1. **Audit Metadata:** Date, audited commit SHA, Coinbase OpenAPI spec
   `Last-Modified` / `ETag` (from `metadata.json`), and areas audited.
2. **Findings & Issue Actions Table:** Every confirmed drift item with its area,
   summary, breaking-change status, and outcome (`Opened #NNN`, `Existing #NNN`,
   `Open PR #NNN`, or `Dry-run`).
3. **Coverage & Doc-Link Summary:** Unimplemented `TODO.md` areas and any broken
   doc URLs checked.
4. **No Drift Case:** If zero drift is found, state explicitly which areas and
   endpoints were verified clean.
