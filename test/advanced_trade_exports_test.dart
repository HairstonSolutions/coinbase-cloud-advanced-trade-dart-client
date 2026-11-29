// Imports only the public entrypoint so this file fails to compile if any of
// the types used below stop being exported from it.
import 'package:coinbase_cloud_advanced_trade_client/advanced_trade.dart';
import 'package:test/test.dart';

void main() {
  group('advanced_trade.dart exports', () {
    test('create order results are usable from the public entrypoint', () {
      final CreateOrderResult success = OrderSuccess.fromCBJson({
        'success': true,
        'success_response': {
          'order_id': 'order-1',
          'product_id': 'BCH-USDC',
          'side': 'SELL',
          'client_order_id': 'client-1',
        },
      });
      final CreateOrderResult rejected = OrderRejected.fromCBJson({
        'success': false,
        'error_response': {
          'new_order_failure_reason': 'INSUFFICIENT_FUND',
          'message': 'Insufficient balance',
        },
      });

      expect(success, isA<OrderSuccess>());
      expect((success as OrderSuccess).orderId, 'order-1');
      expect(rejected, isA<OrderRejected>());
      expect((rejected as OrderRejected).reason, isA<OrderRejectReason>());
    });

    test('list products filters are usable from the public entrypoint', () {
      expect(
          ContractExpiryType.fromCB('PERPETUAL'), ContractExpiryType.perpetual);
      expect(ExpiringContractStatus.fromCB('STATUS_ALL'),
          ExpiringContractStatus.all);
      expect(FuturesUnderlyingType.fromCB('FUTURES_UNDERLYING_TYPE_OTC'),
          FuturesUnderlyingType.otc);
      expect(
          ProductsSortOrder.fromCB('PRODUCTS_SORT_ORDER_LIST_TIME_DESCENDING'),
          ProductsSortOrder.listTimeDescending);
      expect(ProductType.fromCB('FUTURE_GROUP'), ProductType.futureGroup);
    });

    test(
        'equity product models and enums are usable from the public entrypoint',
        () {
      expect(EquityProductSubtype.fromCB('EQUITY_PRODUCT_SUBTYPE_ETF'),
          EquityProductSubtype.etf);
      expect(EquityTradingSession.fromCB('EQUITY_TRADING_SESSION_NORMAL'),
          EquityTradingSession.normal);
      expect(EquityTradeDateType.fromCB('TRADE_DATE_TYPE_REGULAR'),
          EquityTradeDateType.regular);

      final details = EquityProductDetails(
        equitySubtype: EquityProductSubtype.commonStock,
        tradingDayInfo: EquityTradingDayInfo(
          tradeDateType: EquityTradeDateType.regular,
          tradingSessions: [
            EquityTradingSessionWindow(
              sessionType: EquityTradingSession.normal,
            ),
          ],
        ),
        recentTradingDays: TradingDayData(tradingDays: []),
        equityTradingFlags: EquityTradingFlags(tradable: true),
      );
      expect(details.equityTradingFlags?.tradable, isTrue);

      const metadata = EquityOrderMetadata(
        equityTradingSession: EquityTradingSession.normal,
        displayedOrderConfig: DisplayedOrderConfig.marketGfd,
      );
      expect(metadata.displayedOrderConfig, DisplayedOrderConfig.marketGfd);
      expect(DisplayedOrderConfig.fromCB('LIMIT_GFD'),
          DisplayedOrderConfig.limitGfd);
    });
  });
}
