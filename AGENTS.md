# AGENTS.md

A Dart client for the Coinbase Advanced Trade API, published to pub.dev as
`coinbase_cloud_advanced_trade_client`. `CLAUDE.md` is a symlink to this file.

## Hard rules

These protect real money and a real account. They are not style preferences.

- Never use the credentials in `COINBASE_API_KEY_NAME` / `COINBASE_PRIVATE_KEY` to place, edit or cancel orders, or to
  move funds. Exercise those code paths with mocks, `previewOrder` / `editOrderPreview`, or skipped integration tests.
- Never rename or delete the `default` portfolio.
- Ask before `git push`, before adding or upgrading a dependency in `pubspec.yaml`, and before deleting files unrelated
  to the change you are making. Deleting or renaming files as part of your own refactor is fine.

## Layout

- `lib/src/rest/` — one file or folder per Coinbase API area (orders, products, accounts, portfolios, public, …).
- `lib/src/models/` — data models; order configurations live in `lib/src/models/orders/`.
- `lib/src/services/network.dart` — `get`, `getAuthorized`, `postAuthorized`, `putAuthorized`, `deleteAuthorized`.
  Every public REST function takes an optional `CoinbaseHttpOptions options` (base URL, timeout, `http.Client`) and
  forwards it here; new functions must do the same.
- `lib/src/services/tools.dart` — parsing helpers (`nullableDecimal`, `requiredDecimal`, `nullableInt`, …).
- `lib/advanced_trade.dart` — the public export surface. Export new public models and functions here; callers should
  never need to import `src/`. `test/advanced_trade_exports_test.dart` guards exports that were once missed.

## Conventions

- **Money is `Decimal`.** Every price, size, balance, fee, rate, increment and total — in models and in function
  parameters — is `Decimal` from `package:decimal`, never `double`, `num` or `String`. Parse with `nullableDecimal` /
  `requiredDecimal`; serialize with `toString()`. `test/models/decimal_precision_test.dart` fails the build otherwise.
- Model nested Coinbase objects as their own classes rather than `Map<String, dynamic>`.
- Use an enum where the Coinbase docs list a fixed set of values. Its `fromCB` must accept `null` and unrecognised
  strings and return an unknown/unspecified member rather than throw.
- New models get `fromCBJson`, `toJson` / `fromJson` where the neighbours have them, and a `toString()` override that
  prints every field in the existing `{field=value, …}` format.
- Errors surface as `CoinbaseException` (and its `CoinbaseTimeoutException` / `CoinbaseTransportException`
  subclasses). Getters with a nullable return type return `null` on a `404`.
- Link the Coinbase API reference for each new endpoint in its doc comment, and check the link resolves.

## Tests

- `dart test --reporter=expanded` runs everything; append a path to target one file. Run the full suite before you
  finish.
- New REST functions get two kinds of test:
  1. **Mock tests** using mockito's `MockClient` (generated from `test/mocks.dart`), with response bodies taken from
     the Coinbase docs. These must cover every new code path. After changing `@GenerateMocks`, regenerate with
     `dart run build_runner build --delete-conflicting-outputs`.
  2. **Integration tests** against the live API. Groups that need credentials use `skip: constants.ciSkip` (runs only
     when `SKIP_TESTS=false`); tests that create or delete account state use `skip: constants.skipDT`
     (`SKIP_DESTRUCTIVE_TESTS=false`). Public-endpoint tests need no skip — they run in CI. Print the response before
     the `expect`s so a live run shows what Coinbase actually returned.
- For bug fixes, write the failing test first where practical.

## Before opening a PR

CI (`.github/workflows/ci.yml`, Dart 3.13.3) runs these; run them locally first:

```shell
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos --fatal-warnings
dart test --reporter=expanded
```

- **Update `CHANGELOG.md` under the `# latest` heading** at the top of the file — every PR that changes behaviour,
  the public API, dependencies or CI. Add `# latest` if a release has just consumed it. At release, `# latest` is
  renamed to the version number.
- **Keep entries very short.** One bullet per user-visible change, one line, two at most. Name the API and say what
  changed, then link the issue — nothing else. When a single issue includes multiple user-visible changes, use one
  top-level summary bullet with the issue link once and nest each change underneath it as a sub-bullet without
  repeating the link. The why, the history and the investigation belong in the PR description, not the changelog.

  ```markdown
  - Add `createTriggerBracketOrderGTC` for take profit / stop loss orders ([#130](https://github.com/HairstonSolutions/coinbase-cloud-advanced-trade-dart-client/issues/130))
  - `getOrder` returns `null` on a 404 instead of throwing ([#110](https://github.com/HairstonSolutions/coinbase-cloud-advanced-trade-dart-client/issues/110))
  - **Breaking:** order prices and sizes are `Decimal`, not `String` ([#111](https://github.com/HairstonSolutions/coinbase-cloud-advanced-trade-dart-client/issues/111))
  - Equity (stock) order metadata and example ([#134](https://github.com/HairstonSolutions/coinbase-cloud-advanced-trade-dart-client/issues/134))
    - Add `EquityOrderMetadata` and `DisplayedOrderConfig`, and optional `equityOrderMetadata` on `createMarketOrder`, `createLimitOrder`, and `previewOrder`
    - Add `displayedOrderConfig` and `equityTradingSession` fields to `Order`
    - Add equity (stock) order example (`example/equity_order_example.dart`)
  ```

  Prefix breaking changes with **Breaking:**. Only when callers must rewrite code, add one short before/after snippet
  per release, not per bullet.
- Keep the diff focused on one change, with a short summary in the PR description.
- If requirements are unclear, ask, or open a draft PR that states the open questions.

## Environment setup (Linux / cloud agents)

Installs the Dart SDK:

```shell
sudo apt-get update && sudo apt-get install apt-transport-https
wget -qO- https://dl-ssl.google.com/linux/linux_signing_key.pub \
  | sudo gpg  --dearmor -o /usr/share/keyrings/dart.gpg
echo 'deb [signed-by=/usr/share/keyrings/dart.gpg arch=amd64] https://storage.googleapis.com/download.dartlang.org/linux/debian stable main' \
  | sudo tee /etc/apt/sources.list.d/dart_stable.list
sudo apt-get update && sudo apt-get install dart
dart pub get
```
