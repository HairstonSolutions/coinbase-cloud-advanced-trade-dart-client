import 'dart:io' show Platform, exit, stderr;

import 'package:coinbase_cloud_advanced_trade_client/advanced_trade.dart';
import 'package:decimal/decimal.dart';

final Map<String, String> envVars = Platform.environment;
final String? apiKeyName = envVars['COINBASE_API_KEY_NAME'];
final String? privateKeyPEM = envVars['COINBASE_PRIVATE_KEY'];

const Set<String> _knownValueFlags = {
  'side',
  'shares',
  'notional',
  'limit',
  'tif',
  'session',
  'product-id',
};

// Equity (Stock) order example.
//
// Coinbase equity orders require the canonical `product_id` returned by the
// Products API rather than the display ticker (e.g. `AAPL`, `COIN`), plus
// `equity_order_metadata` specifying the trading session and time in force:
//
//   - Market orders: `market_market_ioc` with `DisplayedOrderConfig.marketGfd`,
//     supported only during `EquityTradingSession.normal`.
//   - Limit orders: `limit_limit_gtc` with `DisplayedOrderConfig.limitGfd` or
//     `DisplayedOrderConfig.limitGtc`.
//   - Extended hours (`pre_market`, `after_hours`, `overnight`,
//     `multi_session`): require a limit order with a positive whole-share
//     `baseSize`; `quoteSize` and fractional shares are not supported.
//   - Attached orders (TP/SL brackets) are not supported for equities.
//
// By default this script runs as a dry run: it resolves the ticker to its
// canonical `product_id`, inspects `Product.equityProductDetails`, validates
// the equity order constraints, and prints the exact request that would be
// sent without placing an order. (Coinbase currently rejects
// `POST /orders/preview` for `EQUITY` products with HTTP 403
// `PERMISSION_DENIED`.) Pass `--place` to actually submit the order.
//
// Examples:
//   # Dry-run a $10 notional market buy of AAPL during normal hours
//   dart run equity_order_example.dart AAPL --notional=10
//
//   # Dry-run a 1-share GFD limit buy of AAPL at $200.00
//   dart run equity_order_example.dart AAPL --shares=1 --limit=200.00
//
//   # Dry-run an after-hours GTC whole-share limit buy of COIN
//   dart run equity_order_example.dart COIN --shares=1 --limit=250.00 \
//       --session=after_hours --tif=gtc
//
//   # Skip the ticker scan when you already know the canonical product_id
//   dart run equity_order_example.dart AAPL --product-id=<canonical-id> \
//       --shares=1 --limit=200.00
//
//   # Submit the order (real funds! Requires credentials)
//   dart run equity_order_example.dart AAPL --shares=1 --limit=200.00 --place
//
// Set COINBASE_API_KEY_NAME and COINBASE_PRIVATE_KEY to query authorized
// product details and to place orders with --place.
void main(List<String> args) async {
  final parsed = _parseArgs(args);
  if (parsed.showHelp) {
    _printUsage();
    return;
  }

  final place = parsed.place;
  final hasCredentials = apiKeyName != null && privateKeyPEM != null;
  if (place && !hasCredentials) {
    stderr.writeln(
        'Please set the COINBASE_API_KEY_NAME and COINBASE_PRIVATE_KEY '
        'environment variables before running with --place.');
    exit(1);
  }

  final ticker = parsed.ticker;
  final sideArg = (parsed.values['side'] ?? 'buy').toLowerCase();
  final side = switch (sideArg) {
    'buy' => OrderSide.buy,
    'sell' => OrderSide.sell,
    _ => _failUsage('Unsupported --side="$sideArg". Use buy or sell.'),
  };

  final sessionArg = (parsed.values['session'] ?? 'normal').toLowerCase();
  final session = switch (sessionArg) {
    'normal' => EquityTradingSession.normal,
    'pre_market' => EquityTradingSession.preMarket,
    'after_hours' => EquityTradingSession.afterHours,
    'overnight' => EquityTradingSession.overnight,
    'multi_session' => EquityTradingSession.multiSession,
    _ =>
      _failUsage('Unsupported --session="$sessionArg". Use normal, pre_market, '
          'after_hours, overnight, or multi_session.'),
  };

  final sharesFlag = parsed.values['shares'];
  final notionalFlag = parsed.values['notional'];
  final limitFlag = parsed.values['limit'];
  final tifFlag = parsed.values['tif']?.toLowerCase();
  final knownProductId = parsed.values['product-id'];

  if (sharesFlag != null && notionalFlag != null) {
    _failUsage('Provide either --shares or --notional, not both.');
  }

  final limitPrice =
      limitFlag != null ? _parsePositive(limitFlag, 'limit') : null;
  final isLimit = limitPrice != null;

  if (!isLimit && session != EquityTradingSession.normal) {
    _failUsage(
        'Market orders are supported only during the normal session. Pass '
        '--limit=<price> for $sessionArg.');
  }
  if (isLimit && notionalFlag != null) {
    _failUsage('Limit equity orders require --shares, not --notional.');
  }
  if (session != EquityTradingSession.normal && notionalFlag != null) {
    _failUsage('Extended-hours sessions require whole-share --shares, not '
        '--notional.');
  }

  final Decimal? quoteSize =
      notionalFlag != null ? _parsePositive(notionalFlag, 'notional') : null;
  final Decimal? baseSize = quoteSize == null
      ? (sharesFlag != null
          ? _parsePositive(sharesFlag, 'shares')
          : Decimal.one)
      : null;

  if (session != EquityTradingSession.normal &&
      (baseSize == null || !baseSize.isInteger)) {
    _failUsage(
        'Extended-hours sessions ($sessionArg) require a positive whole-share '
        '--shares quantity.');
  }

  final DisplayedOrderConfig displayedOrderConfig;
  if (isLimit) {
    displayedOrderConfig = switch (tifFlag ?? 'gfd') {
      'gfd' => DisplayedOrderConfig.limitGfd,
      'gtc' => DisplayedOrderConfig.limitGtc,
      final other => _failUsage(
          'Unsupported --tif="$other" for limit orders. Use gfd or gtc.'),
    };
  } else {
    if (tifFlag != null && tifFlag != 'gfd') {
      _failUsage('Market equity orders only support --tif=gfd (MARKET_GFD).');
    }
    displayedOrderConfig = DisplayedOrderConfig.marketGfd;
  }

  final credential = hasCredentials
      ? Credential(apiKeyName: apiKeyName!, privateKeyPEM: privateKeyPEM!)
      : null;

  // 1. Resolve the display ticker to Coinbase's canonical equity product_id.
  final Product product;
  if (knownProductId != null) {
    final loaded = credential != null
        ? await getProductAuthorized(
            productId: knownProductId,
            credential: credential,
          )
        : await getProduct(productId: knownProductId);
    if (loaded == null) {
      stderr.writeln('Equity product $knownProductId not found.');
      exit(1);
    }
    if (ProductType.fromCB(loaded.productType) != ProductType.equity) {
      stderr.writeln(
          'Product $knownProductId has product_type=${loaded.productType}, '
          'expected EQUITY.');
      exit(1);
    }
    final loadedTicker =
        (loaded.equityProductDetails?.ticker ?? loaded.baseCurrencyId)
            ?.toUpperCase();
    if (loadedTicker != ticker) {
      stderr.writeln(
          'Product $knownProductId is ticker ${loadedTicker ?? 'unknown'}, '
          'which does not match requested ticker $ticker.');
      exit(1);
    }
    product = loaded;
  } else {
    print('Looking up canonical product_id for equity ticker $ticker...');
    final found = await _findEquityByTicker(ticker, credential: credential);
    if (found == null) {
      stderr.writeln('No equity product found for ticker $ticker.');
      exit(1);
    }
    product = found;
  }

  final details = product.equityProductDetails;
  final flags = details?.equityTradingFlags;
  print('Resolved equity product:');
  print('  productId:     ${product.productId}');
  print('  ticker:        ${details?.ticker ?? product.baseCurrencyId}');
  print('  name:          ${details?.shortName ?? product.displayName}');
  print('  price:         ${product.price ?? 'n/a (market closed)'}');
  print('  session:       ${details?.currentSession?.toCB()}');
  print('  fractionable:  ${details?.fractionable}');
  print('  tradingHalted: ${details?.tradingHalted}');
  if (flags != null) {
    print('  flags:         tradable=${flags.tradable}, '
        'buyEnabled=${flags.buyEnabled}, sellEnabled=${flags.sellEnabled}, '
        'buyWhole=${flags.buyWholeShares}, '
        'buyFractional=${flags.buyFractionalShares}, '
        'buyNotional=${flags.buyNotional}');
  }

  // 2. Validate equity tradability, side eligibility, and sizing flags.
  if (details?.tradingHalted == true) {
    stderr.writeln('Refusing order: trading is currently halted for $ticker.');
    exit(1);
  }
  if (flags?.tradable == false) {
    stderr.writeln('Refusing order: $ticker is not tradable.');
    exit(1);
  }
  if (side == OrderSide.buy && details?.liquidateOnly == true) {
    stderr.writeln(
        'Refusing order: $ticker is liquidate-only (buy orders disabled).');
    exit(1);
  }
  if (side == OrderSide.buy && flags?.buyEnabled == false) {
    stderr.writeln('Refusing order: buy orders are disabled for $ticker.');
    exit(1);
  }
  if (side == OrderSide.sell && flags?.sellEnabled == false) {
    stderr.writeln('Refusing order: sell orders are disabled for $ticker.');
    exit(1);
  }

  if (quoteSize != null) {
    if (details?.fractionable == false) {
      stderr.writeln(
          'Refusing order: $ticker is not fractionable (notional orders '
          'unsupported).');
      exit(1);
    }
    if (side == OrderSide.buy && flags?.buyNotional == false) {
      stderr.writeln(
          'Refusing order: notional buy orders are disabled for $ticker.');
      exit(1);
    }
    if (side == OrderSide.sell && flags?.sellNotional == false) {
      stderr.writeln(
          'Refusing order: notional sell orders are disabled for $ticker.');
      exit(1);
    }
  } else if (baseSize != null && !baseSize.isInteger) {
    if (details?.fractionable == false) {
      stderr.writeln(
          'Refusing order: $ticker does not support fractional shares.');
      exit(1);
    }
    if (side == OrderSide.buy && flags?.buyFractionalShares == false) {
      stderr.writeln(
          'Refusing order: fractional buy shares are disabled for $ticker.');
      exit(1);
    }
    if (side == OrderSide.sell && flags?.sellFractionalShares == false) {
      stderr.writeln(
          'Refusing order: fractional sell shares are disabled for $ticker.');
      exit(1);
    }
  } else if (baseSize != null) {
    if (side == OrderSide.buy && flags?.buyWholeShares == false) {
      stderr.writeln(
          'Refusing order: whole-share buy orders are disabled for $ticker.');
      exit(1);
    }
    if (side == OrderSide.sell && flags?.sellWholeShares == false) {
      stderr.writeln(
          'Refusing order: whole-share sell orders are disabled for $ticker.');
      exit(1);
    }
  }

  // 3. Snap prices and sizes to exact multiples of the product's increments:
  //    floor buy limits (never above the user's max), ceil sell limits (never
  //    below the user's min), and floor share quantities.
  final priceIncrement = product.priceIncrement ?? product.quoteIncrement;
  final baseIncrement = product.baseIncrement;

  final Decimal? quantizedLimitPrice =
      (limitPrice != null && priceIncrement != null)
          ? _quantizeToIncrement(
              limitPrice,
              priceIncrement,
              roundUp: side == OrderSide.sell,
            )
          : limitPrice;
  final Decimal? quantizedBaseSize = (baseSize != null && baseIncrement != null)
      ? _quantizeToIncrement(baseSize, baseIncrement, roundUp: false)
      : baseSize;

  if (quantizedLimitPrice != null && quantizedLimitPrice <= Decimal.zero) {
    stderr.writeln(
        'Limit price $limitPrice rounds down to zero at price_increment '
        '$priceIncrement.');
    exit(64);
  }
  if (quantizedBaseSize != null && quantizedBaseSize <= Decimal.zero) {
    stderr.writeln(
        'Share quantity $baseSize rounds down to zero at base_increment '
        '$baseIncrement.');
    exit(64);
  }

  final equityOrderMetadata = EquityOrderMetadata(
    equityTradingSession: session,
    displayedOrderConfig: displayedOrderConfig,
  );

  final Map<String, dynamic> orderConfiguration = isLimit
      ? {
          'limit_limit_gtc': {
            'base_size': quantizedBaseSize!.toString(),
            'limit_price': quantizedLimitPrice!.toString(),
            'post_only': false,
          },
        }
      : {
          'market_market_ioc': {
            if (quoteSize != null) 'quote_size': quoteSize.toString(),
            if (quantizedBaseSize != null)
              'base_size': quantizedBaseSize.toString(),
          },
        };

  print('\nOrder request summary:');
  print('  product_id:            ${product.productId}');
  print('  side:                  ${side.toCB()}');
  print('  order_configuration:   $orderConfiguration');
  print('  equity_order_metadata: ${equityOrderMetadata.toCBJson()}');

  if (!place) {
    print('\nDry run only. Re-run with --place to submit the equity order.');
    return;
  }

  // 4. Submit the equity order.
  final clientOrderId =
      'equity-${ticker.toLowerCase()}-${DateTime.now().millisecondsSinceEpoch}';
  final CreateOrderResult result = isLimit
      ? await createLimitOrder(
          clientOrderId: clientOrderId,
          productId: product.productId!,
          side: side,
          baseSize: quantizedBaseSize!,
          limitPrice: quantizedLimitPrice!,
          equityOrderMetadata: equityOrderMetadata,
          credential: credential!,
        )
      : await createMarketOrder(
          clientOrderId: clientOrderId,
          productId: product.productId!,
          side: side,
          quoteSize: quoteSize,
          baseSize: quantizedBaseSize,
          equityOrderMetadata: equityOrderMetadata,
          credential: credential!,
        );

  switch (result) {
    case OrderSuccess():
      print('\nOrder created: orderId=${result.orderId}');
      // 5. Read the order back to confirm Coinbase stored the equity metadata.
      final placed =
          await getOrder(orderId: result.orderId, credential: credential);
      print('Placed order: $placed');
      print('productType=${placed?.productType?.toCB()} '
          'status=${placed?.status?.toCB()} '
          'displayedOrderConfig=${placed?.displayedOrderConfig?.toCB()} '
          'equityTradingSession=${placed?.equityTradingSession?.toCB()}');
    case OrderRejected():
      stderr.writeln('\nOrder rejected: ${result.reason} - ${result.message}');
      exit(1);
  }
}

class _ParsedArgs {
  final bool showHelp;
  final bool place;
  final String ticker;
  final Map<String, String> values;

  const _ParsedArgs({
    required this.showHelp,
    required this.place,
    required this.ticker,
    required this.values,
  });
}

_ParsedArgs _parseArgs(List<String> args) {
  if (args.contains('--help') || args.contains('-h')) {
    return const _ParsedArgs(
      showHelp: true,
      place: false,
      ticker: '',
      values: {},
    );
  }

  bool place = false;
  final values = <String, String>{};
  final positional = <String>[];

  for (final arg in args) {
    if (arg == '--place') {
      place = true;
      continue;
    }

    if (arg.startsWith('-')) {
      if (!arg.startsWith('--')) {
        _failUsage('Unknown option "$arg".');
      }
      final eqIndex = arg.indexOf('=');
      if (eqIndex == -1) {
        final name = arg.substring(2);
        if (_knownValueFlags.contains(name)) {
          _failUsage('Option "--$name" requires a value using "=" syntax: '
              '--$name=<value>.');
        }
        _failUsage('Unknown option "$arg".');
      }
      final name = arg.substring(2, eqIndex);
      final value = arg.substring(eqIndex + 1);
      if (!_knownValueFlags.contains(name)) {
        _failUsage('Unknown option "--$name".');
      }
      if (value.isEmpty) {
        _failUsage('Option "--$name" requires a non-empty value.');
      }
      if (values.containsKey(name)) {
        _failUsage('Option "--$name" was specified more than once.');
      }
      values[name] = value;
      continue;
    }

    positional.add(arg);
  }

  if (positional.isEmpty) {
    _failUsage('Missing required <ticker> argument.');
  }
  if (positional.length > 1) {
    _failUsage(
        'Unexpected extra positional argument(s): ${positional.skip(1).join(', ')}. '
        'Pass options using --name=<value> syntax.');
  }

  return _ParsedArgs(
    showHelp: false,
    place: place,
    ticker: positional.first.toUpperCase(),
    values: values,
  );
}

/// Snaps [value] to an exact multiple of [increment].
///
/// When [roundUp] is `false`, floors to the largest multiple <= [value].
/// When [roundUp] is `true`, ceils to the smallest multiple >= [value].
Decimal _quantizeToIncrement(
  Decimal value,
  Decimal increment, {
  required bool roundUp,
}) {
  if (increment <= Decimal.zero) {
    return value;
  }
  final ratio = value / increment;
  final ticks = roundUp ? ratio.ceil() : ratio.floor();
  return Decimal.fromBigInt(ticks) * increment;
}

/// Scans pages of EQUITY products until a product matching [ticker] is found,
/// stopping early instead of fetching every equity page.
Future<Product?> _findEquityByTicker(
  String ticker, {
  Credential? credential,
}) async {
  String? cursor;
  while (true) {
    final page = credential != null
        ? await getProductsPageAuthorized(
            productType: ProductType.equity,
            limit: 1000,
            cursor: cursor,
            credential: credential,
          )
        : await getProductsPage(
            productType: ProductType.equity,
            limit: 1000,
            cursor: cursor,
          );

    for (final product in page.items) {
      final candidate =
          product.equityProductDetails?.ticker ?? product.baseCurrencyId;
      if (candidate != null && candidate.toUpperCase() == ticker) {
        return product;
      }
    }

    if (!page.hasNext ||
        page.nextCursor == null ||
        page.nextCursor!.isEmpty ||
        page.nextCursor == cursor) {
      return null;
    }
    cursor = page.nextCursor;
  }
}

Decimal _parsePositive(String raw, String name) {
  final parsed = Decimal.tryParse(raw);
  if (parsed == null || parsed <= Decimal.zero) {
    _failUsage('--$name must be a positive decimal number (got "$raw").');
  }
  return parsed;
}

Never _failUsage(String message) {
  stderr.writeln(message);
  _printUsage();
  exit(64);
}

void _printUsage() {
  stderr.writeln(
      'Usage: dart run equity_order_example.dart <ticker> [options]\n'
      '\n'
      'Options:\n'
      '  --side=buy|sell               Order side (default: buy)\n'
      '  --shares=<qty>                Share quantity (base_size; default: 1)\n'
      '  --notional=<usd>              Dollar amount (quote_size; normal-session market only)\n'
      '  --limit=<price>               Limit price (places a limit order instead of market)\n'
      '  --tif=gfd|gtc                 Time in force for limit orders (default: gfd)\n'
      '  --session=normal|pre_market|after_hours|overnight|multi_session\n'
      '                                Trading session (default: normal)\n'
      '  --product-id=<id>             Skip ticker scan using a known canonical product_id\n'
      '  --place                       Submit the order (default is dry run)');
}
