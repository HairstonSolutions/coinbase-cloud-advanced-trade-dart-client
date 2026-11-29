import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_session.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/displayed_order_config.dart';

/// Equity-specific order instructions for order creation and preview requests.
///
/// For equity products (`product_type: EQUITY`), pass this on `createMarketOrder`,
/// `createLimitOrder`, or `previewOrder` to select the trading session and
/// time-in-force instruction.
class EquityOrderMetadata {
  /// Trading session in which the equity order may execute.
  ///
  /// Defaults to [EquityTradingSession.normal] on Coinbase when omitted.
  /// Market orders are supported only during [EquityTradingSession.normal].
  /// Non-normal sessions require a limit order with a positive whole-share
  /// `baseSize`.
  final EquityTradingSession? equityTradingSession;

  /// Time-in-force instruction for the equity order.
  ///
  /// Use [DisplayedOrderConfig.marketGfd] with market orders, or
  /// [DisplayedOrderConfig.limitGfd] / [DisplayedOrderConfig.limitGtc] with
  /// limit orders.
  final DisplayedOrderConfig? displayedOrderConfig;

  /// Creates an [EquityOrderMetadata] instance.
  const EquityOrderMetadata({
    this.equityTradingSession,
    this.displayedOrderConfig,
  });

  /// Creates an [EquityOrderMetadata] from a Coinbase JSON object.
  EquityOrderMetadata.fromCBJson(Map<String, dynamic> json)
      : equityTradingSession = json['equity_trading_session'] != null
            ? EquityTradingSession.fromCB(json['equity_trading_session'])
            : null,
        displayedOrderConfig = json['displayed_order_config'] != null
            ? DisplayedOrderConfig.fromCB(json['displayed_order_config'])
            : null;

  /// Creates an [EquityOrderMetadata] from a JSON object.
  EquityOrderMetadata.fromJson(Map<String, dynamic> json)
      : equityTradingSession = json['equityTradingSession'] != null
            ? EquityTradingSession.fromCB(json['equityTradingSession'])
            : null,
        displayedOrderConfig = json['displayedOrderConfig'] != null
            ? DisplayedOrderConfig.fromCB(json['displayedOrderConfig'])
            : null;

  /// Converts this [EquityOrderMetadata] to a Coinbase JSON object.
  Map<String, dynamic> toCBJson() => {
        if (equityTradingSession != null)
          'equity_trading_session': equityTradingSession!.toCB(),
        if (displayedOrderConfig != null)
          'displayed_order_config': displayedOrderConfig!.toCB(),
      };

  /// Converts this [EquityOrderMetadata] to a JSON object.
  Map<String, dynamic> toJson() => {
        if (equityTradingSession != null)
          'equityTradingSession': equityTradingSession!.toCB(),
        if (displayedOrderConfig != null)
          'displayedOrderConfig': displayedOrderConfig!.toCB(),
      };

  @override
  String toString() {
    return '{'
        'equityTradingSession=$equityTradingSession, '
        'displayedOrderConfig=$displayedOrderConfig'
        '}';
  }
}
