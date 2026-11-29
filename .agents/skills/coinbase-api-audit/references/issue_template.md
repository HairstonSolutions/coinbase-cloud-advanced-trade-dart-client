# GitHub Issue Deduplication, Grouping & Template

Follow these rules whenever confirmed API drift is found during an audit.

## 1. Mandatory Deduplication Checks

Before calling `gh issue create`, check **all three** sources so you never file a duplicate:

1. **Open issues** (fetch once at the start of the audit):
   ```shell
   gh issue list --state open --limit 200 --json number,title,body,labels,url
   ```
2. **Open pull requests** (a fix may already be in flight):
   ```shell
   gh pr list --state open --limit 100 --json number,title,body,url
   ```
3. **Recently closed issues** (confirm the finding wasn't recently fixed on another branch or deliberately closed as won't-fix):
   ```shell
   gh issue list --state closed --search "<symbol or endpoint keyword>" --limit 20 --json number,title,state,url
   ```

Also check `CHANGELOG.md` (`# latest`) and `git log -n 20 --oneline` so you are auditing against the current branch state accurately.

- If an **open issue already covers** the drift: do **not** open a new issue. Record the existing issue URL in the final audit report. (Only comment on an existing issue if the user explicitly asks you to update existing issues.)
- If an **open PR already fixes** the drift: do **not** open a new issue. Record the PR URL in the final audit report.

## 2. Grouping & Scoping Rules

Group drift into **cohesive, implementation-ready issues** matching this repository's history (e.g. #126, #127, #130, #132, #136):

- **One issue per logical unit of work:**
  - All missing/drifted query parameters & response fields on a single endpoint (e.g., List Fills filters).
  - One unmodeled nested object hierarchy + its enums (e.g., `Product.future_product_details` / `FcmTradingSessionDetails`).
  - One drifted enum (or tightly coupled set of enum values on one model, e.g., `OrderStatus` missing `QUEUED` / `CANCEL_QUEUED` / `EDIT_QUEUED`).
  - One newly added order configuration variant (e.g., `twap_limit_gtd` or `scaled_limit_gtc`).
  - One missing public export batch (e.g., models missing from `advanced_trade.dart` / `models.dart`).
  - One broken-doc-links sweep if multiple `docs.cdp.coinbase.com` links in `lib/` or `TODO.md` return non-200.
- **Avoid extremes:**
  - Never bundle unrelated API areas into a single giant "API drift" megabug.
  - Never spam separate issues for individual sibling fields on the same model.

## 3. Issue Title Guidelines

- Be specific and name the Dart symbol, endpoint, or model and the exact drift.
- Keep under ~90 characters.
- Examples in this repository's style:
  - `OrderStatus lacks QUEUED, CANCEL_QUEUED and EDIT_QUEUED, so resting orders read as unknown`
  - `Model Product.equity_product_details (EquityProductDetails) from the List Products response`
  - `Use List<OrderStatus> instead of List<String> for orderStatus filter in getOrdersPage / getOrders`
  - `Export PreviewOrderResponse and CancelOrdersResult from advanced_trade.dart and models.dart`

## 4. Issue Body Template

Use this structure when calling `gh issue create`:

```markdown
## Summary

<1–3 sentences stating what drifted between the Coinbase Advanced Trade API docs and this codebase. Link the exact verified Coinbase API reference URL(s) and cite the local file path(s), symbol(s), and current commit SHA.>

Verified against live Coinbase docs on YYYY-MM-DD (repo commit `<short-sha>`).

## Documented vs. Current Implementation

| Item | Coinbase Docs | Current Codebase (`lib/...`) |
| :--- | :--- | :--- |
| `<wire_field_or_param>` | `<type / enum values / behavior>` | `<missing / raw Map / String / wrong name>` |

### Schema / Details

<List exact wire names, types, enum values, nested classes, and Dart type mappings following `AGENTS.md`: `Decimal` for money/quantities, `DateTime?` for RFC 3339 timestamps, `int?` for counts, typed enums with null/unknown fallback `fromCB(String?)`, nested objects as classes.>

## Impact

- <Explain user-visible impact: e.g. silent data loss, unrecognized enum falling back to unknown, unable to pass documented filter, precision loss, or 404/broken link.>
- **Breaking change?** <No / Yes — explain what callers would need to update if breaking.>

## Acceptance Criteria

- [ ] <Concrete model / enum / REST function / export changes>
- [ ] Monetary and quantity fields use `Decimal` (keeping `test/models/decimal_precision_test.dart` green)
- [ ] Models implement `fromCBJson`, `fromJson`, `toJson`, and `toString()` (and enums handle `null` / unknown values in `fromCB`)
- [ ] Public symbols are exported from `lib/advanced_trade.dart` (and `lib/models.dart` for models/enums)
- [ ] Doc comment links to the verified Coinbase API reference URL
- [ ] Mock tests (and integration tests where applicable) cover the new/updated behavior
- [ ] `CHANGELOG.md` updated under `# latest`
- [ ] `dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos --fatal-warnings`, and `dart test --reporter=expanded` pass
```

## 5. Creating the Issue

Create each verified, non-duplicate issue with:

```shell
gh issue create --title "<title>" --body "<body_markdown>"
```

(Prefer passing the body via `--body-file /tmp/coinbase-api-audit/issue_<slug>.md` to avoid shell quoting issues.)
