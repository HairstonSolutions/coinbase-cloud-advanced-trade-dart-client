# Coinbase Cloud Exchange Dart Client Examples

This directory contains examples of how to use the Coinbase Cloud Exchange Dart Client.

## Portfolios Example

To run the portfolios example, you will need to create a `Credential` object with your API key and secret. You can get these from the Coinbase Advanced Trade API website.

https://docs.cdp.coinbase.com/advanced-trade/docs/welcome/

Then, you can run the example from the root of the project like this:

```
dart example/portfolios_example.dart
```

## Equity (Stock) Order Example

`equity_order_example.dart` resolves a stock ticker (such as `AAPL` or `COIN`) to its canonical Coinbase `product_id`, inspects `Product.equityProductDetails`, builds `EquityOrderMetadata` for the requested trading session and time in force (`MARKET_GFD`, `LIMIT_GFD`, or `LIMIT_GTC`), and runs as a dry run by default (Coinbase currently rejects `POST /orders/preview` for equity products with HTTP 403). Pass `--place` to actually submit the order.

```shell
# Dry-run a $10 notional market buy during normal trading hours
dart run example/equity_order_example.dart AAPL --notional=10

# Dry-run a 1-share GFD limit buy at $200.00
dart run example/equity_order_example.dart AAPL --shares=1 --limit=200.00

# Dry-run an after-hours GTC whole-share limit buy
dart run example/equity_order_example.dart COIN --shares=1 --limit=250.00 --session=after_hours --tif=gtc

# Submit the order
dart run example/equity_order_example.dart AAPL --shares=1 --limit=200.00 --place
```
