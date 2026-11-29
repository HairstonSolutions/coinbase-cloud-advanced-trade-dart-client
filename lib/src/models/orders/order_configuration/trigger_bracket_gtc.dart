import 'package:coinbase_cloud_advanced_trade_client/src/services/tools.dart';
import 'package:decimal/decimal.dart';

/// A bracket (Take Profit / Stop Loss) order that is good until canceled.
class TriggerBracketGTC {
  /// The amount of base currency to buy or sell on the order.
  ///
  /// Must be omitted when used inside an `attached_order_configuration` on
  /// order creation because the attached order inherits the parent order size.
  final Decimal? baseSize;

  /// The specified take-profit limit price at which the order should execute.
  final Decimal? limitPrice;

  /// The price level (in quote currency) where the position will be exited
  /// (stop-loss trigger price).
  ///
  /// When this price is reached, Coinbase places a stop-limit order with a
  /// limit 5% below the trigger for sells (5% above for buys), so the stop
  /// loss will not fill past that band.
  final Decimal? stopTriggerPrice;

  /// Creates a [TriggerBracketGTC] order configuration.
  TriggerBracketGTC({
    this.baseSize,
    this.limitPrice,
    this.stopTriggerPrice,
  });

  /// Creates a [TriggerBracketGTC] from a JSON object.
  TriggerBracketGTC.fromJson(Map<String, dynamic> json)
      : baseSize = nullableDecimal(json, 'baseSize'),
        limitPrice = nullableDecimal(json, 'limitPrice'),
        stopTriggerPrice = nullableDecimal(json, 'stopTriggerPrice');

  /// Converts a [TriggerBracketGTC] to a JSON object.
  Map<String, dynamic> toJson() => {
        'baseSize': baseSize?.toString(),
        'limitPrice': limitPrice?.toString(),
        'stopTriggerPrice': stopTriggerPrice?.toString(),
      };

  /// Creates a [TriggerBracketGTC] from a Coinbase JSON object.
  TriggerBracketGTC.fromCBJson(Map<String, dynamic> json)
      : baseSize = nullableDecimal(json, 'base_size'),
        limitPrice = nullableDecimal(json, 'limit_price'),
        stopTriggerPrice = nullableDecimal(json, 'stop_trigger_price');

  /// Converts a [TriggerBracketGTC] to a Coinbase JSON object.
  ///
  /// Null fields are omitted so attached TP/SL configurations do not send a
  /// `base_size` key.
  Map<String, dynamic> toCBJson() => {
        if (baseSize != null) 'base_size': baseSize.toString(),
        if (limitPrice != null) 'limit_price': limitPrice.toString(),
        if (stopTriggerPrice != null)
          'stop_trigger_price': stopTriggerPrice.toString(),
      };

  @override
  String toString() {
    String all = '{'
        'baseSize=$baseSize, limitPrice=$limitPrice, '
        'stopTriggerPrice=$stopTriggerPrice'
        '}';
    return all;
  }
}
