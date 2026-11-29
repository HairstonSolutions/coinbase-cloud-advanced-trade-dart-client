import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trade_date_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_session_window.dart';

/// Trading day schedule information for an equity venue.
class EquityTradingDayInfo {
  /// The venue identifier.
  final String? venueId;

  /// The trading date in `YYYY-MM-DD` format.
  final String? date;

  /// The classification of this trading date (regular, early close, full close).
  final EquityTradeDateType? tradeDateType;

  /// The holiday name, if this date is a holiday or early close.
  final String? holidayName;

  /// The schedule version identifier.
  final String? versionId;

  /// The trading session windows for this date.
  final List<EquityTradingSessionWindow>? tradingSessions;

  /// Creates an [EquityTradingDayInfo] instance.
  EquityTradingDayInfo({
    this.venueId,
    this.date,
    this.tradeDateType,
    this.holidayName,
    this.versionId,
    this.tradingSessions,
  });

  /// Creates an [EquityTradingDayInfo] from a Coinbase JSON object.
  EquityTradingDayInfo.fromCBJson(Map<String, dynamic> json)
      : venueId = json['venue_id'],
        date = json['date'],
        tradeDateType = EquityTradeDateType.fromCB(json['trade_date_type']),
        holidayName = json['holiday_name'],
        versionId = json['version_id'],
        tradingSessions = (json['trading_sessions'] as List<dynamic>?)
            ?.map((e) => EquityTradingSessionWindow.fromCBJson(
                e as Map<String, dynamic>))
            .toList();

  /// Creates an [EquityTradingDayInfo] from a JSON object.
  EquityTradingDayInfo.fromJson(Map<String, dynamic> json)
      : venueId = json['venueId'],
        date = json['date'],
        tradeDateType = EquityTradeDateType.fromCB(json['tradeDateType']),
        holidayName = json['holidayName'],
        versionId = json['versionId'],
        tradingSessions = (json['tradingSessions'] as List<dynamic>?)
            ?.map((e) =>
                EquityTradingSessionWindow.fromJson(e as Map<String, dynamic>))
            .toList();

  /// Converts an [EquityTradingDayInfo] to a JSON object.
  Map<String, dynamic> toJson() => {
        'venueId': venueId,
        'date': date,
        'tradeDateType': tradeDateType?.toCB(),
        'holidayName': holidayName,
        'versionId': versionId,
        'tradingSessions': tradingSessions?.map((e) => e.toJson()).toList(),
      };

  @override
  String toString() {
    return '{'
        'venueId=$venueId, '
        'date=$date, '
        'tradeDateType=$tradeDateType, '
        'holidayName=$holidayName, '
        'versionId=$versionId, '
        'tradingSessions=$tradingSessions'
        '}';
  }
}
