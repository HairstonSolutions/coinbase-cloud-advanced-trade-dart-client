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
  });
}
