import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_day_info.dart';

/// A collection of recent equity trading day schedules.
class TradingDayData {
  /// The list of trading days.
  final List<EquityTradingDayInfo>? tradingDays;

  /// Creates a [TradingDayData] instance.
  TradingDayData({this.tradingDays});

  /// Creates a [TradingDayData] from a Coinbase JSON object.
  TradingDayData.fromCBJson(Map<String, dynamic> json)
      : tradingDays = (json['trading_days'] as List<dynamic>?)
            ?.map((e) =>
                EquityTradingDayInfo.fromCBJson(e as Map<String, dynamic>))
            .toList();

  /// Creates a [TradingDayData] from a JSON object.
  TradingDayData.fromJson(Map<String, dynamic> json)
      : tradingDays = (json['tradingDays'] as List<dynamic>?)
            ?.map(
                (e) => EquityTradingDayInfo.fromJson(e as Map<String, dynamic>))
            .toList();

  /// Converts a [TradingDayData] to a JSON object.
  Map<String, dynamic> toJson() => {
        'tradingDays': tradingDays?.map((e) => e.toJson()).toList(),
      };

  @override
  String toString() {
    return '{tradingDays=$tradingDays}';
  }
}
