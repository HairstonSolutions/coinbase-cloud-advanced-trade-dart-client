import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/models.dart';
import 'package:decimal/decimal.dart';
import 'package:test/test.dart';

import '../../tools.dart';

void main() {
  group('Equity product enums', () {
    test('EquityProductSubtype round-trips every documented value', () {
      expect(EquityProductSubtype.values.map((e) => e.toCB()), [
        'EQUITY_PRODUCT_SUBTYPE_UNSPECIFIED',
        'EQUITY_PRODUCT_SUBTYPE_COMMON_STOCK',
        'EQUITY_PRODUCT_SUBTYPE_PREFERRED_STOCK',
        'EQUITY_PRODUCT_SUBTYPE_PREFERRED_ADR',
        'EQUITY_PRODUCT_SUBTYPE_SPECIAL_STOCK',
        'EQUITY_PRODUCT_SUBTYPE_INDEX',
        'EQUITY_PRODUCT_SUBTYPE_WARRANT',
        'EQUITY_PRODUCT_SUBTYPE_ADR',
        'EQUITY_PRODUCT_SUBTYPE_RIGHTS',
        'EQUITY_PRODUCT_SUBTYPE_SHARES_OF_BENEFICIAL_INTEREST',
        'EQUITY_PRODUCT_SUBTYPE_CERTIFICATES',
        'EQUITY_PRODUCT_SUBTYPE_UNITS',
        'EQUITY_PRODUCT_SUBTYPE_DEBT_ISSUE',
        'EQUITY_PRODUCT_SUBTYPE_OPTION',
        'EQUITY_PRODUCT_SUBTYPE_ETF',
      ]);
      for (final e in EquityProductSubtype.values) {
        expect(EquityProductSubtype.fromCB(e.toCB()), e);
      }
      expect(
          EquityProductSubtype.fromCB(null), EquityProductSubtype.unspecified);
      expect(EquityProductSubtype.fromCB('NOPE'),
          EquityProductSubtype.unspecified);
    });

    test('EquityTradingSession round-trips every documented value', () {
      expect(EquityTradingSession.values.map((e) => e.toCB()), [
        'UNKNOWN_EQUITY_TRADING_SESSION',
        'EQUITY_TRADING_SESSION_NORMAL',
        'EQUITY_TRADING_SESSION_AFTER_HOURS',
        'EQUITY_TRADING_SESSION_MULTI_SESSION',
        'EQUITY_TRADING_SESSION_OVERNIGHT',
        'EQUITY_TRADING_SESSION_PRE_MARKET',
      ]);
      for (final e in EquityTradingSession.values) {
        expect(EquityTradingSession.fromCB(e.toCB()), e);
      }
      expect(EquityTradingSession.fromCB(null), EquityTradingSession.unknown);
      expect(EquityTradingSession.fromCB('NOPE'), EquityTradingSession.unknown);
    });

    test('EquityTradeDateType round-trips every documented value', () {
      expect(EquityTradeDateType.values.map((e) => e.toCB()), [
        'TRADE_DATE_TYPE_UNSPECIFIED',
        'TRADE_DATE_TYPE_REGULAR',
        'TRADE_DATE_TYPE_EARLY_CLOSE',
        'TRADE_DATE_TYPE_FULL_CLOSE',
      ]);
      for (final e in EquityTradeDateType.values) {
        expect(EquityTradeDateType.fromCB(e.toCB()), e);
      }
      expect(EquityTradeDateType.fromCB(null), EquityTradeDateType.unspecified);
      expect(
          EquityTradeDateType.fromCB('NOPE'), EquityTradeDateType.unspecified);
    });
  });

  group('EquityProductDetails model', () {
    late Map<String, dynamic> exampleProductMap;

    setUp(() async {
      final raw = await getJsonFromFile('models/examples/equity_product.json');
      exampleProductMap = jsonDecode(raw) as Map<String, dynamic>;
    });

    void assertEquityDetails(EquityProductDetails details) {
      expect(details.equitySubtype, EquityProductSubtype.commonStock);
      expect(details.fractionable, isTrue);
      expect(details.liquidateOnly, isFalse);
      expect(details.ticker, 'EXMP');
      expect(details.description, 'EXAMPLE CORP COMMON STOCK');
      expect(details.tradingHalted, isTrue);
      expect(
          details.tradingHaltedStartTime, DateTime.utc(2026, 11, 27, 15, 0, 0));
      expect(
          details.tradingHaltedEndTime, DateTime.utc(2026, 11, 27, 15, 15, 0));
      expect(details.fractionalNotionalMinSize, Decimal.parse('1.25'));
      expect(details.cik, '0001439124');
      expect(details.shortName, 'Example Corp');
      expect(
          details.companyDescription, 'Example Corp builds example widgets.');
      expect(details.companyWebsite, 'https://example.com');
      expect(details.currentSession, EquityTradingSession.normal);
      expect(details.opol, 'XNAS');

      final dayInfo = details.tradingDayInfo!;
      expect(dayInfo.venueId, 'apex');
      expect(dayInfo.date, '2026-11-27');
      expect(dayInfo.tradeDateType, EquityTradeDateType.earlyClose);
      expect(dayInfo.holidayName, 'Black Friday Early Close');
      expect(dayInfo.versionId, 'v1');
      expect(dayInfo.tradingSessions, hasLength(2));

      final preMarket = dayInfo.tradingSessions![0];
      expect(preMarket.sessionType, EquityTradingSession.preMarket);
      expect(preMarket.sessionStartTime, DateTime.utc(2026, 11, 27, 9, 0, 0));
      expect(preMarket.sessionEndTime, DateTime.utc(2026, 11, 27, 14, 30, 0));
      expect(preMarket.supportFractional, isFalse);
      expect(preMarket.limitOnly, isTrue);

      final normal = dayInfo.tradingSessions![1];
      expect(normal.sessionType, EquityTradingSession.normal);
      expect(normal.sessionStartTime, DateTime.utc(2026, 11, 27, 14, 30, 0));
      expect(normal.sessionEndTime, DateTime.utc(2026, 11, 27, 18, 0, 0));
      expect(normal.supportFractional, isTrue);
      expect(normal.limitOnly, isFalse);

      final recent = details.recentTradingDays!;
      expect(recent.tradingDays, hasLength(2));
      expect(recent.tradingDays![0].date, '2026-11-26');
      expect(
          recent.tradingDays![0].tradeDateType, EquityTradeDateType.fullClose);
      expect(recent.tradingDays![0].holidayName, 'Thanksgiving Day');
      expect(recent.tradingDays![0].tradingSessions, isEmpty);

      expect(recent.tradingDays![1].date, '2026-11-25');
      expect(recent.tradingDays![1].tradeDateType, EquityTradeDateType.regular);
      expect(recent.tradingDays![1].tradingSessions, hasLength(1));
      expect(recent.tradingDays![1].tradingSessions![0].sessionType,
          EquityTradingSession.afterHours);
      expect(recent.tradingDays![1].tradingSessions![0].sessionEndTime,
          DateTime.utc(2026, 11, 26, 0, 44, 30));

      final flags = details.equityTradingFlags!;
      expect(flags.tradable, isTrue);
      expect(flags.searchable, isTrue);
      expect(flags.buyEnabled, isTrue);
      expect(flags.buyWholeShares, isTrue);
      expect(flags.buyFractionalShares, isTrue);
      expect(flags.buyNotional, isTrue);
      expect(flags.sellEnabled, isTrue);
      expect(flags.sellWholeShares, isTrue);
      expect(flags.sellFractionalShares, isFalse);
      expect(flags.sellNotional, isFalse);
    }

    test('parses Product.equityProductDetails from Coinbase JSON', () {
      final product = Product.fromCBJson(exampleProductMap);

      expect(product.productType, 'EQUITY');
      expect(product.equityProductDetails, isNotNull);
      assertEquityDetails(product.equityProductDetails!);
    });

    test('round-trips through toJson / fromJson and JSON encode / decode', () {
      final product = Product.fromCBJson(exampleProductMap);
      final encoded = jsonEncode(product.toJson());
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;

      // Decimal field stays serialized as a String.
      final encodedDetails =
          decoded['equityProductDetails'] as Map<String, dynamic>;
      expect(encodedDetails['fractionalNotionalMinSize'], '1.25');

      final roundTripped = Product.fromJson(decoded);
      expect(roundTripped.equityProductDetails, isNotNull);
      assertEquityDetails(roundTripped.equityProductDetails!);
    });

    test('parses empty payloads without throwing', () {
      final details = EquityProductDetails.fromCBJson({});
      expect(details.equitySubtype, EquityProductSubtype.unspecified);
      expect(details.currentSession, EquityTradingSession.unknown);
      expect(details.fractionable, isNull);
      expect(details.liquidateOnly, isNull);
      expect(details.ticker, isNull);
      expect(details.description, isNull);
      expect(details.tradingHalted, isNull);
      expect(details.tradingHaltedStartTime, isNull);
      expect(details.tradingHaltedEndTime, isNull);
      expect(details.fractionalNotionalMinSize, isNull);
      expect(details.cik, isNull);
      expect(details.shortName, isNull);
      expect(details.companyDescription, isNull);
      expect(details.companyWebsite, isNull);
      expect(details.tradingDayInfo, isNull);
      expect(details.opol, isNull);
      expect(details.recentTradingDays, isNull);
      expect(details.equityTradingFlags, isNull);

      final roundTripped = EquityProductDetails.fromJson(details.toJson());
      expect(roundTripped.equitySubtype, EquityProductSubtype.unspecified);
      expect(roundTripped.currentSession, EquityTradingSession.unknown);
      expect(roundTripped.fractionalNotionalMinSize, isNull);

      final dayInfo = EquityTradingDayInfo.fromCBJson({});
      expect(dayInfo.tradeDateType, EquityTradeDateType.unspecified);
      expect(dayInfo.tradingSessions, isNull);
      expect(EquityTradingDayInfo.fromJson(dayInfo.toJson()).tradingSessions,
          isNull);

      final session = EquityTradingSessionWindow.fromCBJson({});
      expect(session.sessionType, EquityTradingSession.unknown);
      expect(session.sessionStartTime, isNull);
      expect(session.sessionEndTime, isNull);
      expect(EquityTradingSessionWindow.fromJson(session.toJson()).sessionType,
          EquityTradingSession.unknown);

      final data = TradingDayData.fromCBJson({});
      expect(data.tradingDays, isNull);
      expect(TradingDayData.fromJson(data.toJson()).tradingDays, isNull);

      final flags = EquityTradingFlags.fromCBJson({});
      expect(flags.tradable, isNull);
      expect(EquityTradingFlags.fromJson(flags.toJson()).tradable, isNull);
    });

    test('toString includes every field on all equity models', () {
      final product = Product.fromCBJson(exampleProductMap);
      final details = product.equityProductDetails!;

      expect(product.toString(), contains('equityProductDetails:'));

      final detailsStr = details.toString();
      for (final field in [
        'equitySubtype=',
        'fractionable=',
        'liquidateOnly=',
        'ticker=',
        'description=',
        'tradingHalted=',
        'tradingHaltedStartTime=',
        'tradingHaltedEndTime=',
        'fractionalNotionalMinSize=',
        'cik=',
        'shortName=',
        'companyDescription=',
        'companyWebsite=',
        'tradingDayInfo=',
        'currentSession=',
        'opol=',
        'recentTradingDays=',
        'equityTradingFlags=',
      ]) {
        expect(detailsStr, contains(field));
      }

      final dayStr = details.tradingDayInfo!.toString();
      for (final field in [
        'venueId=',
        'date=',
        'tradeDateType=',
        'holidayName=',
        'versionId=',
        'tradingSessions=',
      ]) {
        expect(dayStr, contains(field));
      }

      final sessionStr =
          details.tradingDayInfo!.tradingSessions!.first.toString();
      for (final field in [
        'sessionType=',
        'sessionStartTime=',
        'sessionEndTime=',
        'supportFractional=',
        'limitOnly=',
      ]) {
        expect(sessionStr, contains(field));
      }

      expect(details.recentTradingDays!.toString(), contains('tradingDays='));

      final flagsStr = details.equityTradingFlags!.toString();
      for (final field in [
        'tradable=',
        'searchable=',
        'buyEnabled=',
        'buyWholeShares=',
        'buyFractionalShares=',
        'buyNotional=',
        'sellEnabled=',
        'sellWholeShares=',
        'sellFractionalShares=',
        'sellNotional=',
      ]) {
        expect(flagsStr, contains(field));
      }
    });
  });
}
