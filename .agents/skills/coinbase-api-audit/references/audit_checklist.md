# Coinbase Advanced Trade API Audit Checklist

Use this reference alongside the generated spec summaries in `/tmp/coinbase-api-audit/`
to systematically compare the Dart codebase against the live Coinbase Advanced Trade
REST API documentation.

## 1. Area-to-Codebase Mapping

| Spec Area (`by_area/<area>.md`) | REST Implementation | Models & Enums | Coverage Status |
| :--- | :--- | :--- | :--- |
| `accounts` | `lib/src/rest/accounts.dart` | `lib/src/models/account.dart` | Implemented |
| `orders` | `lib/src/rest/orders/orders.dart`, `lib/src/rest/orders/fills.dart` | `lib/src/models/orders/**`, `lib/src/models/cancel_orders.dart`, `lib/src/models/fill.dart` | Implemented |
| `products` | `lib/src/rest/products/products.dart`, `lib/src/rest/products/list_products.dart`, `lib/src/rest/products/trades.dart` | `lib/src/models/product.dart`, `lib/src/models/products/**`, `lib/src/models/product_book.dart`, `lib/src/models/candle.dart`, `lib/src/models/trade.dart`, `lib/src/models/ticker.dart` | Implemented |
| `public` | `lib/src/rest/public/products.dart`, `lib/src/rest/public/server_time.dart`, `lib/src/rest/products/list_products.dart` | Same as `products` + `lib/src/models/server_time.dart` | Implemented |
| `portfolios` | `lib/src/rest/portfolios.dart` | `lib/src/models/portfolio.dart`, `lib/src/models/portfolio_breakdown.dart` | Implemented |
| `fees` | `lib/src/rest/fees.dart` | `lib/src/models/transaction_summary.dart`, `lib/src/models/fee_tier.dart`, `lib/src/models/goods_and_services_tax.dart`, `lib/src/models/volume_breakdown.dart` | Implemented |
| `payment_methods` | `lib/src/rest/payment_methods.dart` | `lib/src/models/payment_method.dart` | Implemented |
| `data_api` | `lib/src/rest/data.dart` | `lib/src/models/key_permissions.dart` | Implemented |
| `converts` | *(not yet implemented)* | *(none)* | Tracked in `TODO.md` |
| `futures` | *(not yet implemented)* | *(none)* | Tracked in `TODO.md` |
| `perpetuals` | *(not yet implemented — marked deprecated in Coinbase docs as INTX)* | *(none)* | Tracked in `TODO.md` |

Cross-cutting files to always audit:
- `lib/advanced_trade.dart`, `lib/models.dart`, `lib/coinbase_cloud_advanced_trade_client.dart`
- `lib/src/services/network.dart`, `lib/src/services/pagination.dart`, `lib/src/services/signature.dart`, `lib/src/services/tools.dart`
- `lib/src/models/coinbase_http_options.dart`, `lib/src/models/credential.dart`, `lib/src/models/error.dart`, `lib/src/models/page.dart`
- `TODO.md`

---

## 2. Drift Categories to Check in Every Implemented Area

For every endpoint in an implemented area, compare the live spec (`by_area/<area>.md`)
AND the per-endpoint Mintlify markdown page (`<web_url>.md`) against the Dart code:

### A. Endpoint Routing & Coverage
- HTTP method (`GET`, `POST`, `PUT`, `DELETE`) and path (`/api/v3/brokerage/...`) match the docs exactly.
- Path parameters are interpolated safely and match documented names.
- Newly added endpoints in an implemented area (or brand-new REST areas not listed in `TODO.md`) are flagged.
- Endpoints deprecated or removed by Coinbase are flagged (both in Dart code and in `TODO.md`).

### B. Request Parameters & Request Bodies
- Every documented query parameter is supported (unless explicitly deprecated for legacy keys only).
- Array query parameters check `explode` semantics: Coinbase uses repeated query params (`?product_ids=A&product_ids=B`, `explode: true`), **not** comma-joined strings, unless documented otherwise.
- Filter parameters whose OpenAPI schema defines a fixed `enum` accept typed Dart enums (not raw `String` / `List<String>`), per repo convention (e.g., #127, #136).
- Every request body field (e.g., `order_configuration` variants, `attached_order_configuration`, edit order fields, preview order fields, portfolio move fields) matches documented wire names, required/optional status, and serialization format.
- Monetary inputs (`price`, `size`, `amount`, etc.) are typed `Decimal` and serialized with `.toString()`.

### C. Response Models & Nested Objects
- Every documented response field is parsed in `fromCBJson` and preserved across `fromJson`, `toJson`, and `toString()`.
- Nested Coinbase JSON objects are modeled as dedicated Dart classes under `lib/src/models/` — **not** dropped silently or left as raw `Map<String, dynamic>` (per `AGENTS.md`).
- Wire keys match the exact snake_case names in the Coinbase docs.
- Nullable / empty-string edge cases: optional decimal fields that Coinbase sends as `""` (e.g. unbounded tier caps, spot `max_leverage`, unbilled `fee`) use `nullableDecimal`, not `requiredDecimal`.

### D. Enums
- Compare every Dart enum in `lib/src/models/` against `enums.md` and the area's schema:
  - Missing enum members (e.g., Coinbase added `QUEUED`, `CANCEL_QUEUED`, `EDIT_QUEUED`, or new order types / reject reasons / product subtypes / venues / account platforms).
  - Wrong wire string values in `toCB()` / `fromCB()`.
  - Fixed-value string fields documented as OpenAPI enums that are still typed as raw `String` in Dart models.
  - `fromCB(String?)` must accept `null` and unrecognized strings and return an unknown/unspecified member rather than throwing.

### E. Monetary & Type Conventions (`AGENTS.md`)
- Every price, size, balance, fee, rate, increment, notional, percentage, slippage, margin, buffer, leverage, and total is `Decimal` (`package:decimal`), never `double`, `num`, or `String`.
- Counts (e.g., `number_of_fills`, `num_products`) are `int?`.
- RFC 3339 timestamps are `DateTime?` (null-guarded in both `fromCBJson` and `fromJson`).

### F. Pagination, Errors & HTTP Options
- Paginated endpoints handle `has_next` and `cursor` (or `limit` / `offset` where Coinbase uses offset pagination) accurately, and expose both a single-page helper (`get*Page`) and an auto-paginating helper where appropriate.
- Every public REST function accepts an optional `CoinbaseHttpOptions options` parameter and forwards it to `services/network.dart`.
- Single-resource nullable getters (`getOrder`, `getAccount`, `getProduct`, `getProductAuthorized`, `getPaymentMethod`, etc.) return `null` on HTTP `404` and throw `CoinbaseException` on other non-200 status codes.

### G. Auth & Transport
- Check Coinbase CDP authentication docs (JWT signing algorithms such as ES256 and Ed25519/EdDSA, base URLs, headers) against `lib/src/services/signature.dart`, `lib/src/models/credential.dart`, and `lib/src/services/network.dart`.

### H. Public Export Surface
- Every public REST function, model class, and enum under `lib/src/` is exported from `lib/advanced_trade.dart` (and every public model/enum from `lib/models.dart`) so callers never need to import `src/`.

### I. Documentation Links
- Run `fetch_coinbase_spec.py --check-doc-urls` to verify every `docs.cdp.coinbase.com` URL in `lib/` and `TODO.md` resolves with HTTP 200 and points to the right endpoint.

---

## 3. False-Positive Filters (Do NOT Flag as Drift)

Before treating a difference as drift, filter out these intentional non-drift items:

1. **Dart type upgrades over wire types:** Coinbase sends decimals, timestamps, and some integer counts as JSON `string`. Typing them as `Decimal`, `DateTime`, or `int` in Dart is the repo's explicit convention, not drift.
2. **Convenience wrappers:** Multiple Dart functions targeting one Coinbase endpoint (e.g., `createMarketOrder`, `createLimitOrder`, `createStopLimitOrderGTC`, `createStopLimitOrderGTD`, `createTriggerBracketOrderGTC` all calling `POST /api/v3/brokerage/orders`) are intentional ergonomic helpers.
3. **Already-tracked unimplemented areas in `TODO.md`:** Unchecked `Convert` and `US Derivatives (Futures)` endpoints in `TODO.md` are known backlog items. Summarize them in the audit report, but do **not** open individual issues for each already-listed unchecked endpoint unless the user explicitly asks for coverage backlog issues.
   - **Exception:** DO open an issue if Coinbase adds a **brand-new** REST endpoint or area not listed in `TODO.md`, or deprecates/removes an endpoint (e.g., `INTX` / Perpetuals marked deprecated).
4. **Deprecated legacy-key-only params/fields:** Parameters explicitly marked `**(Deprecated)** ... Only applicable for legacy keys` (such as `retail_portfolio_id` on `GET /accounts` where CDP keys ignore it) are generally not worth filing unless actively causing errors. Mention them briefly in the audit summary instead.
5. **Unverified spec-only surprises:** Always cross-check a finding from `advanced-trade-spec.yaml` against the corresponding live per-endpoint `.md` doc (`<web_url>.md`) before opening an issue, because Mintlify `.md` pages include prose notes (e.g., Equities notes, deprecation banners) and can be updated more recently than the bundled YAML.
