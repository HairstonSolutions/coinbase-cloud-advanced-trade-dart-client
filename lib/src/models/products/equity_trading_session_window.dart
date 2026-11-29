import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_session.dart';

/// A trading session window for an equity product on a given trading day.
class EquityTradingSessionWindow {
  /// The type of trading session.
  final EquityTradingSession? sessionType;

  /// The start time of the trading session.
  final DateTime? sessionStartTime;

  /// The end time of the trading session.
  final DateTime? sessionEndTime;

  /// Whether fractional share orders are supported in this session.
  final bool? supportFractional;

  /// Whether only limit orders are accepted in this session.
  final bool? limitOnly;

  /// Creates an [EquityTradingSessionWindow] instance.
  EquityTradingSessionWindow({
    this.sessionType,
    this.sessionStartTime,
    this.sessionEndTime,
    this.supportFractional,
    this.limitOnly,
  });

  /// Creates an [EquityTradingSessionWindow] from a Coinbase JSON object.
  EquityTradingSessionWindow.fromCBJson(Map<String, dynamic> json)
      : sessionType = EquityTradingSession.fromCB(json['session_type']),
        sessionStartTime = DateTime.tryParse(json['session_start_time'] ?? ''),
        sessionEndTime = DateTime.tryParse(json['session_end_time'] ?? ''),
        supportFractional = json['support_fractional'],
        limitOnly = json['limit_only'];

  /// Creates an [EquityTradingSessionWindow] from a JSON object.
  EquityTradingSessionWindow.fromJson(Map<String, dynamic> json)
      : sessionType = EquityTradingSession.fromCB(json['sessionType']),
        sessionStartTime = DateTime.tryParse(json['sessionStartTime'] ?? ''),
        sessionEndTime = DateTime.tryParse(json['sessionEndTime'] ?? ''),
        supportFractional = json['supportFractional'],
        limitOnly = json['limitOnly'];

  /// Converts an [EquityTradingSessionWindow] to a JSON object.
  Map<String, dynamic> toJson() => {
        'sessionType': sessionType?.toCB(),
        'sessionStartTime': sessionStartTime?.toIso8601String(),
        'sessionEndTime': sessionEndTime?.toIso8601String(),
        'supportFractional': supportFractional,
        'limitOnly': limitOnly,
      };

  @override
  String toString() {
    return '{'
        'sessionType=$sessionType, '
        'sessionStartTime=$sessionStartTime, '
        'sessionEndTime=$sessionEndTime, '
        'supportFractional=$supportFractional, '
        'limitOnly=$limitOnly'
        '}';
  }
}
