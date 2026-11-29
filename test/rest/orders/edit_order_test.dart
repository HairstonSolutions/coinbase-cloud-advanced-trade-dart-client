import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/src/models/error.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_configuration.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_side.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/create_order_result.dart';
import 'package:decimal/decimal.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/rest/orders/orders.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';

import '../../mocks.mocks.dart';
import '../../test_constants.dart' as constants;
import '../../test_helpers.dart';

void main() {
  final Logger logger = setupLogger('edit_order_test');

  group('Edit Order', () {
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
    });

    test('editOrder success', () async {
      final mockResponse = '{"success": true, "errors": []}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      final result = await editOrder(
        orderId: '123',
        price: Decimal.parse('100'),
        size: Decimal.parse('1'),
        credential: constants.credentials,
        client: mockClient,
      );

      expect(result.success, isTrue);
      expect(result.errors, isEmpty);

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;
      expect(body['price'], '100');
      expect(body['size'], '1');
    });

    test('editOrder serializes Decimal price and size as plain strings',
        () async {
      final mockResponse = '{"success": true, "errors": []}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      await editOrder(
        orderId: '123',
        price: Decimal.parse('61250.10'),
        size: Decimal.parse('0.12345678'),
        credential: constants.credentials,
        client: mockClient,
      );

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;

      // Decimal normalizes trailing zeros: '61250.10' is sent as '61250.1'.
      expect(body['price'], '61250.1');
      expect(body['size'], '0.12345678');
    });

    test('editOrderPreview serializes Decimal price and size as plain strings',
        () async {
      final mockResponse = '{"errors": []}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      await editOrderPreview(
        orderId: '123',
        price: Decimal.parse('0.00001234'),
        size: Decimal.parse('1e21'),
        credential: constants.credentials,
        client: mockClient,
      );

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;

      // No exponent notation on either end of the range.
      expect(body['price'], '0.00001234');
      expect(body['size'], '1000000000000000000000');
    });

    test('editOrderPreview success', () async {
      final mockResponse = '''{
        "errors": [],
        "slippage": "0.1",
        "order_total": "100.0",
        "commission_total": "1.0",
        "quote_size": "100.0",
        "base_size": "1.0",
        "best_bid": "99.0",
        "best_ask": "100.0",
        "average_filled_price": "100.0"
      }''';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      final result = await editOrderPreview(
        orderId: '123',
        price: Decimal.parse('100'),
        size: Decimal.parse('1'),
        credential: constants.credentials,
        client: mockClient,
      );

      expect(result.errors, isEmpty);
      expect(result.orderTotal, Decimal.parse('100.0'));
      expect(result.commissionTotal, Decimal.parse('1.0'));
      expect(result.bestBid, Decimal.parse('99.0'));
      expect(result.bestAsk, Decimal.parse('100.0'));
      // The preview answers "what will this edit cost me?" as arithmetic.
      expect(
          result.orderTotal! - result.commissionTotal!, Decimal.parse('99.0'));
    });

    test('editOrder failure', () async {
      final mockResponse = '{"error": "bad request"}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 400));

      expect(
          () async => await editOrder(
              orderId: '123',
              price: Decimal.parse('100'),
              size: Decimal.parse('1'),
              credential: constants.credentials,
              client: mockClient),
          throwsA(isA<CoinbaseException>()));
    });

    test('editOrderPreview failure', () async {
      final mockResponse = '{"error": "bad request"}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 400));

      expect(
          () async => await editOrderPreview(
              orderId: '123',
              price: Decimal.parse('100'),
              size: Decimal.parse('1'),
              credential: constants.credentials,
              client: mockClient),
          throwsA(isA<CoinbaseException>()));
    });

    test('editOrder omits optional TP/SL fields when not provided', () async {
      final mockResponse = '{"success": true, "errors": []}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      await editOrder(
        orderId: '123',
        price: Decimal.parse('100'),
        size: Decimal.parse('1'),
        credential: constants.credentials,
        client: mockClient,
      );

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;

      expect(body.containsKey('stop_price'), isFalse);
      expect(body.containsKey('attached_order_configuration'), isFalse);
      expect(body.containsKey('cancel_attached_order'), isFalse);
      expect(body.containsKey('average_entry_price'), isFalse);
    });

    test('editOrder with TP/SL stopPrice and attachedOrderConfiguration',
        () async {
      final mockResponse = '{"success": true, "errors": []}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      final result = await editOrder(
        orderId: 'bracket-order-123',
        price: Decimal.parse('105000.50'),
        size: Decimal.parse('0.002'),
        stopPrice: Decimal.parse('85000.25'),
        attachedOrderConfiguration: OrderConfiguration.triggerBracketGTC(
          limitPrice: Decimal.parse('110000.00'),
          stopTriggerPrice: Decimal.parse('82000.50'),
        ),
        cancelAttachedOrder: false,
        averageEntryPrice: Decimal.parse('90000.75'),
        credential: constants.credentials,
        client: mockClient,
      );

      expect(result.success, isTrue);

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;

      expect(body['order_id'], 'bracket-order-123');
      expect(body['price'], '105000.5');
      expect(body['size'], '0.002');
      expect(body['stop_price'], '85000.25');
      expect(body['cancel_attached_order'], isFalse);
      expect(body['average_entry_price'], '90000.75');
      expect(body['attached_order_configuration'], {
        'trigger_bracket_gtc': {
          'limit_price': '110000',
          'stop_trigger_price': '82000.5',
        },
      });
    });

    test('editOrder with cancelAttachedOrder true', () async {
      final mockResponse = '{"success": true, "errors": []}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      await editOrder(
        orderId: 'order-123',
        price: Decimal.parse('19000.00'),
        size: Decimal.parse('0.001'),
        cancelAttachedOrder: true,
        credential: constants.credentials,
        client: mockClient,
      );

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;

      expect(body['cancel_attached_order'], isTrue);
    });

    test('editOrder throws ArgumentError on empty attachedOrderConfiguration',
        () async {
      expect(
        () async => await editOrder(
          orderId: 'order-123',
          price: Decimal.parse('19000'),
          size: Decimal.parse('0.001'),
          attachedOrderConfiguration: OrderConfiguration.named(),
          credential: constants.credentials,
          client: mockClient,
        ),
        throwsArgumentError,
      );
    });

    test('editOrderPreview with TP/SL stopPrice and attachedOrderConfiguration',
        () async {
      final mockResponse = '{"errors": [], "order_total": "210.01"}';

      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      final result = await editOrderPreview(
        orderId: 'bracket-order-123',
        price: Decimal.parse('105000.50'),
        size: Decimal.parse('0.002'),
        stopPrice: Decimal.parse('85000.25'),
        attachedOrderConfiguration: OrderConfiguration.triggerBracketGTC(
          limitPrice: Decimal.parse('110000.00'),
          stopTriggerPrice: Decimal.parse('82000.50'),
        ),
        cancelAttachedOrder: false,
        averageEntryPrice: Decimal.parse('90000.75'),
        credential: constants.credentials,
        client: mockClient,
      );

      expect(result.errors, isEmpty);
      expect(result.orderTotal, Decimal.parse('210.01'));

      final body = jsonDecode(verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured
          .single as String) as Map<String, dynamic>;

      expect(body['order_id'], 'bracket-order-123');
      expect(body['price'], '105000.5');
      expect(body['size'], '0.002');
      expect(body['stop_price'], '85000.25');
      expect(body['cancel_attached_order'], isFalse);
      expect(body['average_entry_price'], '90000.75');
      expect(body['attached_order_configuration'], {
        'trigger_bracket_gtc': {
          'limit_price': '110000',
          'stop_trigger_price': '82000.5',
        },
      });
    });

    test(
        'editOrderPreview throws ArgumentError on empty attachedOrderConfiguration',
        () async {
      expect(
        () async => await editOrderPreview(
          orderId: 'order-123',
          price: Decimal.parse('19000'),
          size: Decimal.parse('0.001'),
          attachedOrderConfiguration: OrderConfiguration.named(),
          credential: constants.credentials,
          client: mockClient,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Edit Order Integration', skip: constants.skipDT, () {
    test('editOrder updates a trigger bracket GTC order', () async {
      final clientOrderId = DateTime.now().millisecondsSinceEpoch.toString();
      final createResult = await createTriggerBracketOrderGTC(
        clientOrderId: clientOrderId,
        productId: 'BTC-USD',
        side: OrderSide.sell,
        baseSize: Decimal.parse('0.00001'),
        limitPrice: Decimal.parse('200000'),
        stopTriggerPrice: Decimal.parse('10000'),
        credential: constants.credentials,
        isSandbox: false,
      );

      expect(createResult, isA<OrderSuccess>());
      final orderId = (createResult as OrderSuccess).orderId;

      final editResult = await editOrder(
        orderId: orderId,
        price: Decimal.parse('210000'),
        size: Decimal.parse('0.00001'),
        stopPrice: Decimal.parse('12000'),
        credential: constants.credentials,
        isSandbox: false,
      );

      logger.info('Edit Trigger Bracket GTC Order Result: $editResult');

      expect(editResult.success, isTrue);

      final cancelResult = await cancelOrders(
        orderIds: [orderId],
        credential: constants.credentials,
        isSandbox: false,
      );
      expect(cancelResult, isNotNull);
      expect(cancelResult!.canceledOrderResults![0].success, isTrue);
    });
  });
}
