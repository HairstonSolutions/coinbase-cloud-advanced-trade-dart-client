import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_product_subtype.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_day_info.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_flags.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_session.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/trading_day_data.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/tools.dart';
import 'package:decimal/decimal.dart';

/// Equity-specific product details returned by the Coinbase Products API.
class EquityProductDetails {
  /// The subtype classification of the equity product.
  final EquityProductSubtype? equitySubtype;

  /// Whether the equity product supports fractional shares.
  final bool? fractionable;

  /// Whether the equity product is restricted to liquidation-only orders.
  final bool? liquidateOnly;

  /// The display ticker symbol of the security.
  final String? ticker;

  /// A description of the equity security.
  final String? description;

  /// Whether trading is currently halted for this equity product.
  final bool? tradingHalted;

  /// The start time of the current or last trading halt.
  final DateTime? tradingHaltedStartTime;

  /// The end time of the current or last trading halt.
  final DateTime? tradingHaltedEndTime;

  /// The minimum notional size allowed for fractional share orders.
  final Decimal? fractionalNotionalMinSize;

  /// The SEC Central Index Key (CIK) for the issuer.
  final String? cik;

  /// The short display name of the company or security.
  final String? shortName;

  /// A description of the issuing company.
  final String? companyDescription;

  /// The issuing company's website URL.
  final String? companyWebsite;

  /// The current trading day schedule information.
  final EquityTradingDayInfo? tradingDayInfo;

  /// The active equity trading session.
  final EquityTradingSession? currentSession;

  /// The primary listing exchange operating MIC / OPOL identifier.
  final String? opol;

  /// Recent trading day schedule data.
  final TradingDayData? recentTradingDays;

  /// Granular trading permission flags for this equity product.
  final EquityTradingFlags? equityTradingFlags;

  /// Creates an [EquityProductDetails] instance.
  EquityProductDetails({
    this.equitySubtype,
    this.fractionable,
    this.liquidateOnly,
    this.ticker,
    this.description,
    this.tradingHalted,
    this.tradingHaltedStartTime,
    this.tradingHaltedEndTime,
    this.fractionalNotionalMinSize,
    this.cik,
    this.shortName,
    this.companyDescription,
    this.companyWebsite,
    this.tradingDayInfo,
    this.currentSession,
    this.opol,
    this.recentTradingDays,
    this.equityTradingFlags,
  });

  /// Creates an [EquityProductDetails] from a Coinbase JSON object.
  EquityProductDetails.fromCBJson(Map<String, dynamic> json)
      : equitySubtype = EquityProductSubtype.fromCB(json['equity_subtype']),
        fractionable = json['fractionable'],
        liquidateOnly = json['liquidate_only'],
        ticker = json['ticker'],
        description = json['description'],
        tradingHalted = json['trading_halted'],
        tradingHaltedStartTime =
            DateTime.tryParse(json['trading_halted_start_time'] ?? ''),
        tradingHaltedEndTime =
            DateTime.tryParse(json['trading_halted_end_time'] ?? ''),
        fractionalNotionalMinSize =
            nullableDecimal(json, 'fractional_notional_min_size'),
        cik = json['cik'],
        shortName = json['short_name'],
        companyDescription = json['company_description'],
        companyWebsite = json['company_website'],
        tradingDayInfo = json['trading_day_info'] != null
            ? EquityTradingDayInfo.fromCBJson(
                json['trading_day_info'] as Map<String, dynamic>)
            : null,
        currentSession = EquityTradingSession.fromCB(json['current_session']),
        opol = json['opol'],
        recentTradingDays = json['recent_trading_days'] != null
            ? TradingDayData.fromCBJson(
                json['recent_trading_days'] as Map<String, dynamic>)
            : null,
        equityTradingFlags = json['equity_trading_flags'] != null
            ? EquityTradingFlags.fromCBJson(
                json['equity_trading_flags'] as Map<String, dynamic>)
            : null;

  /// Creates an [EquityProductDetails] from a JSON object.
  EquityProductDetails.fromJson(Map<String, dynamic> json)
      : equitySubtype = EquityProductSubtype.fromCB(json['equitySubtype']),
        fractionable = json['fractionable'],
        liquidateOnly = json['liquidateOnly'],
        ticker = json['ticker'],
        description = json['description'],
        tradingHalted = json['tradingHalted'],
        tradingHaltedStartTime =
            DateTime.tryParse(json['tradingHaltedStartTime'] ?? ''),
        tradingHaltedEndTime =
            DateTime.tryParse(json['tradingHaltedEndTime'] ?? ''),
        fractionalNotionalMinSize =
            nullableDecimal(json, 'fractionalNotionalMinSize'),
        cik = json['cik'],
        shortName = json['shortName'],
        companyDescription = json['companyDescription'],
        companyWebsite = json['companyWebsite'],
        tradingDayInfo = json['tradingDayInfo'] != null
            ? EquityTradingDayInfo.fromJson(
                json['tradingDayInfo'] as Map<String, dynamic>)
            : null,
        currentSession = EquityTradingSession.fromCB(json['currentSession']),
        opol = json['opol'],
        recentTradingDays = json['recentTradingDays'] != null
            ? TradingDayData.fromJson(
                json['recentTradingDays'] as Map<String, dynamic>)
            : null,
        equityTradingFlags = json['equityTradingFlags'] != null
            ? EquityTradingFlags.fromJson(
                json['equityTradingFlags'] as Map<String, dynamic>)
            : null;

  /// Converts an [EquityProductDetails] to a JSON object.
  Map<String, dynamic> toJson() => {
        'equitySubtype': equitySubtype?.toCB(),
        'fractionable': fractionable,
        'liquidateOnly': liquidateOnly,
        'ticker': ticker,
        'description': description,
        'tradingHalted': tradingHalted,
        'tradingHaltedStartTime': tradingHaltedStartTime?.toIso8601String(),
        'tradingHaltedEndTime': tradingHaltedEndTime?.toIso8601String(),
        'fractionalNotionalMinSize': fractionalNotionalMinSize?.toString(),
        'cik': cik,
        'shortName': shortName,
        'companyDescription': companyDescription,
        'companyWebsite': companyWebsite,
        'tradingDayInfo': tradingDayInfo?.toJson(),
        'currentSession': currentSession?.toCB(),
        'opol': opol,
        'recentTradingDays': recentTradingDays?.toJson(),
        'equityTradingFlags': equityTradingFlags?.toJson(),
      };

  @override
  String toString() {
    return '{'
        'equitySubtype=$equitySubtype, '
        'fractionable=$fractionable, '
        'liquidateOnly=$liquidateOnly, '
        'ticker=$ticker, '
        'description=$description, '
        'tradingHalted=$tradingHalted, '
        'tradingHaltedStartTime=$tradingHaltedStartTime, '
        'tradingHaltedEndTime=$tradingHaltedEndTime, '
        'fractionalNotionalMinSize=$fractionalNotionalMinSize, '
        'cik=$cik, '
        'shortName=$shortName, '
        'companyDescription=$companyDescription, '
        'companyWebsite=$companyWebsite, '
        'tradingDayInfo=$tradingDayInfo, '
        'currentSession=$currentSession, '
        'opol=$opol, '
        'recentTradingDays=$recentTradingDays, '
        'equityTradingFlags=$equityTradingFlags'
        '}';
  }
}
