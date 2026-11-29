import 'dart:io' show Platform, exit, stderr;

import 'package:coinbase_cloud_advanced_trade_client/advanced_trade.dart';
import 'package:decimal/decimal.dart';

final Map<String, String> envVars = Platform.environment;
final String? apiKeyName = envVars['COINBASE_API_KEY_NAME'];
final String? privateKeyPEM = envVars['COINBASE_PRIVATE_KEY'];

// Take Profit / Stop Loss (trigger_bracket_gtc) example.
//
// Looks up a filled BUY order, then builds a SELL bracket for the same size
// with the take profit and the stop loss a set percentage away from the fill
// price.
//
// By default the bracket is only previewed (POST /orders/preview), which does
// not place anything. Pass --place to actually submit the order.
//
//   dart run tp_sl_bracket_example.dart <orderId> [percent] [--place]
//
// If the API key cannot see the entry order (CDP keys are scoped to a single
// portfolio), pass the entry details by hand instead:
//
//   dart run tp_sl_bracket_example.dart <orderId> [percent] \
//       --product=<productId> --entry=<price> --size=<base size>
//
// Make sure to set the COINBASE_API_KEY_NAME and COINBASE_PRIVATE_KEY
// environment variables before running this example.
void main(List<String> args) async {
  if (apiKeyName == null || privateKeyPEM == null) {
    stderr.writeln(
        'Please set the COINBASE_API_KEY_NAME and COINBASE_PRIVATE_KEY '
        'environment variables.');
    exit(1);
  }

  final place = args.contains('--place');
  final positional = args.where((a) => !a.startsWith('--')).toList();
  if (positional.isEmpty) {
    stderr.writeln(
        'Usage: dart run tp_sl_bracket_example.dart <orderId> [percent] '
        '[--place]');
    exit(64);
  }
  final orderId = positional[0];
  final percent = Decimal.parse(positional.length > 1 ? positional[1] : '3');

  final credential = Credential(
    apiKeyName: apiKeyName!,
    privateKeyPEM: privateKeyPEM!,
  );

  // Optional manual overrides, for when the API key cannot see the entry
  // order (CDP keys are scoped to a single portfolio).
  String? flag(String name) {
    final match = args.where((a) => a.startsWith('--$name='));
    return match.isEmpty ? null : match.first.split('=').last;
  }

  final manualEntry = flag('entry');
  final manualSize = flag('size');
  final manualProduct = flag('product');

  String productId;
  Decimal filledPrice;
  Decimal filledSize;

  if (manualEntry != null && manualSize != null && manualProduct != null) {
    productId = manualProduct;
    filledPrice = Decimal.parse(manualEntry);
    filledSize = Decimal.parse(manualSize);
    print('Entry (manual): $productId BUY $filledSize @ $filledPrice');
  } else {
    // 1. Load the original entry order.
    final entry = await getOrder(orderId: orderId, credential: credential);
    if (entry == null) {
      stderr.writeln('Order $orderId not found. If it lives in a portfolio '
          'this key cannot see, pass --product=<productId> --entry=<price> '
          '--size=<base size>.');
      exit(1);
    }
    print('Entry order: ${entry.productId} ${entry.side} ${entry.status} '
        'filled=${entry.filledSize} @ ${entry.averageFilledPrice}');

    if (entry.side != OrderSide.buy || entry.status != OrderStatus.filled) {
      stderr.writeln('Expected a filled BUY order to bracket.');
      exit(1);
    }
    productId = entry.productId!;
    filledPrice = entry.averageFilledPrice!;
    filledSize = entry.filledSize!;
  }

  // 2. Load the product so prices and size respect its increments.
  final product = await getProduct(productId: productId);
  final quoteScale = product!.quoteIncrement!.scale;
  final baseScale = product.baseIncrement!.scale;

  final entryPrice = filledPrice;
  final offset = (percent / Decimal.fromInt(100)).toDecimal();
  final takeProfit =
      (entryPrice * (Decimal.one + offset)).round(scale: quoteScale);
  final stopLoss =
      (entryPrice * (Decimal.one - offset)).round(scale: quoteScale);
  final baseSize = filledSize.floor(scale: baseScale);

  print('Current price: ${product.price}');
  print('Bracket: SELL $baseSize ${product.baseCurrencyId} '
      'TP=$takeProfit SL=$stopLoss (±$percent% from $entryPrice)');

  // 3. Preview the bracket. Nothing is placed by this call.
  final config = OrderConfiguration.triggerBracketGTC(
    baseSize: baseSize,
    limitPrice: takeProfit,
    stopTriggerPrice: stopLoss,
  );
  print('order_configuration: ${config.toCBMap()}');

  final preview = await previewOrder(
    productId: productId,
    side: OrderSide.sell,
    orderConfiguration: config.toCBMap(),
    credential: credential,
  );
  print('Preview: $preview');

  if (!place) {
    print('\nPreview only. Re-run with --place to submit the bracket order.');
    return;
  }

  // 4. Place the bracket order.
  final result = await createTriggerBracketOrderGTC(
    clientOrderId: 'tpsl-${DateTime.now().millisecondsSinceEpoch}',
    productId: productId,
    side: OrderSide.sell,
    baseSize: baseSize,
    limitPrice: takeProfit,
    stopTriggerPrice: stopLoss,
    credential: credential,
  );
  print('Create result: $result');

  // 5. Read it back to confirm Coinbase stored it as a bracket.
  if (result is OrderSuccess) {
    final placed =
        await getOrder(orderId: result.orderId, credential: credential);
    print('Placed order: $placed');
    print('orderType=${placed?.orderType} '
        'triggerBracketGTC=${placed?.orderConfiguration?.triggerBracketGTC}');
  }
}
