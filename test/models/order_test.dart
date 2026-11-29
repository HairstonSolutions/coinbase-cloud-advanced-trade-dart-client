import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/displayed_order_config.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/equity_order_metadata.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_configuration.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_configuration/trigger_bracket_gtc.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_side.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/product_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/reject_reason.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/trigger_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/order_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/stop_direction.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/time_in_force.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_trading_session.dart';
import 'package:logging/logging.dart';
import 'package:decimal/decimal.dart';
import 'package:test/test.dart';

import '../test_helpers.dart';
import '../tools.dart';

void main() {
  final Logger logger = setupLogger('order_test');
  group('Order Object Injection', () {
    String exampleOrderJsonFile = 'models/examples/order.json';
    String? exampleOrderJson;
    String exampleOrderJsonFile2 = 'models/examples/order2.json';
    String? exampleOrderJson2;
    String openOrderJsonFile = 'models/examples/open-order.json';
    String? openOrderJson;
    String marketOrderJsonFile = 'models/examples/market-order.json';
    String? marketOrderJson;

    setUp(() async {
      exampleOrderJson = await getJsonFromFile(exampleOrderJsonFile);
      exampleOrderJson2 = await getJsonFromFile(exampleOrderJsonFile2);
      openOrderJson = await getJsonFromFile(openOrderJsonFile);
      marketOrderJson = await getJsonFromFile(marketOrderJsonFile);
    });

    test('Example Order JSON Import Object conversion', () {
      var jsonAsMap = jsonDecode(exampleOrderJson!);
      Order? exampleOrder = Order.fromCBJson(jsonAsMap);

      logger.info('Order Object: $exampleOrder');

      expect(exampleOrder.orderId, '0000-000000-000000');
      expect(exampleOrder.status, OrderStatus.pending);
      expect(exampleOrder.settled, true);
    });

    test('Example Order JSON Import Object conversion order configuration', () {
      var jsonAsMap = jsonDecode(exampleOrderJson!);
      Order? exampleOrder = Order.fromCBJson(jsonAsMap);
      expect(exampleOrder.orderConfiguration?.marketIOC?.quoteSize,
          Decimal.parse('10.00'));
      expect(exampleOrder.orderConfiguration?.limitGTC?.limitPrice,
          Decimal.parse('10000.00'));
      expect(exampleOrder.orderConfiguration?.limitGTD?.quoteSize,
          Decimal.parse('10.00'));
      expect(exampleOrder.orderConfiguration?.stopLimitGTC?.stopPrice,
          Decimal.parse('20000.00'));
      expect(exampleOrder.orderConfiguration?.stopLimitGTD?.stopDirection,
          StopDirection.unknownStopDirection);
    });

    test('Example Open Order JSON Import Object conversion', () {
      var jsonAsMap = jsonDecode(openOrderJson!);
      Order? openOrder = Order.fromCBJson(jsonAsMap);

      logger.info('Open Order Object: $openOrder');

      expect(openOrder.orderId, '111111111-1111-1111-1111-11111');
      expect(openOrder.status, OrderStatus.open);
      expect(openOrder.orderType, OrderType.limit);
      expect(openOrder.timeInForce, TimeInForce.goodUntilCancelled);
      expect(openOrder.settled, false);
      expect(openOrder.orderConfiguration?.limitGTC?.postOnly, false);
    });

    test('Example Market Order JSON Import Object conversion', () {
      var jsonAsMap = jsonDecode(marketOrderJson!);
      Order? marketOrder = Order.fromCBJson(jsonAsMap);

      logger.info('Market Order Object: $marketOrder');

      expect(marketOrder.orderId, '22222222-2222-2222-2222-222222222');
      expect(marketOrder.orderType, OrderType.market);
      expect(marketOrder.status, OrderStatus.filled);
      expect(marketOrder.timeInForce, TimeInForce.immediateOrCancel);
      expect(marketOrder.settled, true);
      expect(marketOrder.orderConfiguration?.marketIOC?.quoteSize,
          Decimal.parse('25'));
    });

    test('Example Order JSON Import, Serialize, deserialize', () {
      var jsonAsMap = jsonDecode(exampleOrderJson!);
      Order? exampleOrder = Order.fromCBJson(jsonAsMap);
      var serializedOrder = exampleOrder.toJson();

      Order? deserializedOrder = Order.fromJson(serializedOrder);

      logger.info('Deserialized Order Object: $deserializedOrder');
      logger.info(jsonEncode(deserializedOrder));

      expect(deserializedOrder.orderConfiguration?.marketIOC?.quoteSize,
          Decimal.parse('10.00'));
      expect(deserializedOrder.orderConfiguration?.limitGTC?.limitPrice,
          Decimal.parse('10000.00'));
      expect(deserializedOrder.orderConfiguration?.limitGTD?.quoteSize,
          Decimal.parse('10.00'));
      expect(deserializedOrder.orderConfiguration?.stopLimitGTC?.stopPrice,
          Decimal.parse('20000.00'));
      expect(deserializedOrder.orderConfiguration?.stopLimitGTD?.stopDirection,
          StopDirection.unknownStopDirection);

      logger.info(deserializedOrder.orderConfiguration);
      logger.info(deserializedOrder.orderConfiguration?.toJson());
      logger.info(deserializedOrder.orderConfiguration?.toCBJson());
      logger.info(jsonEncode(deserializedOrder.orderConfiguration?.toCBJson()));
    });

    test('Order parses when the optional enum fields are absent', () {
      // Coinbase omits these on orders that were never rejected or triggered.
      final order = Order.fromCBJson({
        'order_id': '0000-000000-000000',
        'product_id': 'BTC-USD',
        'user_id': '2222-000000-000000',
        'order_configuration': {
          'market_market_ioc': {'quote_size': '10.00'},
        },
        'client_order_id': '11111-000000-000000',
        'created_time': '2021-05-31T09:59:59Z',
      });

      expect(order.orderId, '0000-000000-000000');
      expect(order.side, OrderSide.unknownOrderSide);
      expect(order.status, OrderStatus.unknownOrderStatus);
      expect(order.timeInForce, TimeInForce.unknownTimeInForce);
      expect(order.triggerStatus, TriggerStatus.unknownTriggerStatus);
      expect(order.orderType, OrderType.unknownOrderType);
      expect(order.rejectReason, RejectReason.rejectReasonUnspecified);
      expect(order.productType, ProductType.unknownProductType);
    });

    test('Order parses when the optional enum fields are empty strings', () {
      final order = Order.fromCBJson({
        'order_id': '0000-000000-000000',
        'product_id': 'BTC-USD',
        'user_id': '2222-000000-000000',
        'order_configuration': {
          'market_market_ioc': {'quote_size': '10.00'},
        },
        'side': 'BUY',
        'client_order_id': '11111-000000-000000',
        'status': 'FILLED',
        'time_in_force': 'IMMEDIATE_OR_CANCEL',
        'created_time': '2021-05-31T09:59:59Z',
        'trigger_status': '',
        'order_type': 'MARKET',
        'reject_reason': '',
        'product_type': 'SPOT',
      });

      expect(order.side, OrderSide.buy);
      expect(order.status, OrderStatus.filled);
      expect(order.orderType, OrderType.market);
      expect(order.triggerStatus, TriggerStatus.unknownTriggerStatus);
      expect(order.rejectReason, RejectReason.rejectReasonUnspecified);
    });

    test('Example Order JSON Import, Serialize, II', () {
      var jsonAsMap = jsonDecode(exampleOrderJson2!);
      Order? exampleOrder = Order.fromCBJson(jsonAsMap);
      var serializedOrder = exampleOrder.toJson();

      Order? deserializedOrder = Order.fromJson(serializedOrder);

      logger.info(
          'Deserialized Order as CB Map: ${deserializedOrder.toCBJson()}');
      logger.info(
          'Deserialized Order as CB JSON: ${jsonEncode(deserializedOrder.toCBJson())}');
      logger.info(deserializedOrder.orderConfiguration);
      logger.info(jsonEncode(deserializedOrder.orderConfiguration?.toCBJson()));

      expect(deserializedOrder.orderConfiguration?.marketIOC?.quoteSize,
          Decimal.parse('10.00'));
      expect(deserializedOrder.orderConfiguration?.limitGTC, null);
      expect(deserializedOrder.orderConfiguration?.limitGTD, null);
      expect(deserializedOrder.orderConfiguration?.stopLimitGTC, null);
      expect(deserializedOrder.orderConfiguration?.stopLimitGTD, null);
      expect(deserializedOrder.orderConfiguration?.triggerBracketGTC, null);
    });

    test('TriggerBracketGTC parses, serializes, and formats toString', () {
      final config = TriggerBracketGTC.fromCBJson({
        'base_size': '0.00100000',
        'limit_price': '100000.50',
        'stop_trigger_price': '80000.25',
      });

      expect(config.baseSize, Decimal.parse('0.001'));
      expect(config.limitPrice, Decimal.parse('100000.50'));
      expect(config.stopTriggerPrice, Decimal.parse('80000.25'));

      final cbJson = config.toCBJson();
      expect(cbJson['base_size'], '0.001');
      expect(cbJson['limit_price'], '100000.5');
      expect(cbJson['stop_trigger_price'], '80000.25');

      final roundTripped = TriggerBracketGTC.fromJson(config.toJson());
      expect(roundTripped.baseSize, config.baseSize);
      expect(roundTripped.limitPrice, config.limitPrice);
      expect(roundTripped.stopTriggerPrice, config.stopTriggerPrice);

      expect(config.toString(), contains('baseSize=0.001'));
      expect(config.toString(), contains('limitPrice=100000.5'));
      expect(config.toString(), contains('stopTriggerPrice=80000.25'));
    });

    test('TriggerBracketGTC omits base_size in toCBJson when null', () {
      final attached = TriggerBracketGTC(
        limitPrice: Decimal.parse('1600.50'),
        stopTriggerPrice: Decimal.parse('1300.25'),
      );

      final cbJson = attached.toCBJson();
      expect(cbJson.containsKey('base_size'), isFalse);
      expect(cbJson['limit_price'], '1600.5');
      expect(cbJson['stop_trigger_price'], '1300.25');
    });

    test('OrderConfiguration parses and serializes trigger_bracket_gtc', () {
      final config = OrderConfiguration.triggerBracketGTC(
        baseSize: Decimal.parse('0.001'),
        limitPrice: Decimal.parse('100000.50'),
        stopTriggerPrice: Decimal.parse('80000.25'),
      );

      expect(config.toCBMap(), {
        'trigger_bracket_gtc': {
          'base_size': '0.001',
          'limit_price': '100000.5',
          'stop_trigger_price': '80000.25',
        },
      });
      expect(config.toCBJson(), {
        'order_configuration': {
          'trigger_bracket_gtc': {
            'base_size': '0.001',
            'limit_price': '100000.5',
            'stop_trigger_price': '80000.25',
          },
        },
      });

      final fromJson = OrderConfiguration.fromJson(config.toJson());
      expect(fromJson.triggerBracketGTC?.baseSize, Decimal.parse('0.001'));
      expect(
          fromJson.triggerBracketGTC?.limitPrice, Decimal.parse('100000.50'));
      expect(fromJson.triggerBracketGTC?.stopTriggerPrice,
          Decimal.parse('80000.25'));
      expect(config.toString(), contains('triggerBracketGTC='));
    });

    test('Example Bracket Order JSON Import Object conversion', () async {
      final bracketOrderJson =
          await getJsonFromFile('models/examples/bracket-order.json');
      final jsonAsMap = jsonDecode(bracketOrderJson) as Map<String, dynamic>;
      final bracketOrder = Order.fromCBJson(jsonAsMap);

      logger.info('Bracket Order Object: $bracketOrder');

      expect(bracketOrder.orderId, '33333333-3333-3333-3333-333333333333');
      expect(bracketOrder.orderType, OrderType.bracket);
      expect(OrderType.bracket.toCB(), 'BRACKET');
      expect(bracketOrder.side, OrderSide.sell);
      expect(bracketOrder.originatingOrderId,
          '11111111-1111-1111-1111-111111111111');
      expect(bracketOrder.orderConfiguration?.triggerBracketGTC?.baseSize,
          Decimal.parse('0.001'));
      expect(bracketOrder.orderConfiguration?.triggerBracketGTC?.limitPrice,
          Decimal.parse('100000.50'));
      expect(
          bracketOrder.orderConfiguration?.triggerBracketGTC?.stopTriggerPrice,
          Decimal.parse('80000.25'));
    });

    test('Order parses attached_order_configuration and attached_order_id', () {
      final order = Order.fromCBJson({
        'order_id': 'parent-order-1',
        'product_id': 'ETH-USDC',
        'user_id': 'user-1',
        'order_configuration': {
          'limit_limit_gtc': {
            'base_size': '0.01',
            'limit_price': '1500',
            'post_only': false,
          },
        },
        'attached_order_id': 'attached-order-1',
        'attached_order_configuration': {
          'trigger_bracket_gtc': {
            'limit_price': '1600',
            'stop_trigger_price': '1300',
          },
        },
        'side': 'BUY',
        'client_order_id': 'client-1',
        'status': 'OPEN',
        'time_in_force': 'GOOD_UNTIL_CANCELLED',
        'created_time': '2024-05-31T09:59:59Z',
        'order_type': 'LIMIT',
      });

      expect(order.attachedOrderId, 'attached-order-1');
      expect(order.attachedOrderConfiguration?.triggerBracketGTC?.baseSize,
          isNull);
      expect(order.attachedOrderConfiguration?.triggerBracketGTC?.limitPrice,
          Decimal.parse('1600'));
      expect(
          order.attachedOrderConfiguration?.triggerBracketGTC?.stopTriggerPrice,
          Decimal.parse('1300'));
      expect(order.toCBJson()['attached_order_configuration'], {
        'trigger_bracket_gtc': {
          'limit_price': '1600',
          'stop_trigger_price': '1300',
        },
      });
      expect(order.toString(), contains('attachedOrderId=attached-order-1'));
      expect(order.toString(), contains('attachedOrderConfiguration='));
    });

    test('Order round-trips QUEUED, CANCEL_QUEUED and EDIT_QUEUED statuses',
        () {
      for (final entry in {
        'QUEUED': OrderStatus.queued,
        'CANCEL_QUEUED': OrderStatus.cancelQueued,
        'EDIT_QUEUED': OrderStatus.editQueued,
      }.entries) {
        final order = Order.fromCBJson({
          'order_id': 'queued-order-1',
          'product_id': 'BTC-USD',
          'user_id': 'user-1',
          'order_configuration': {
            'limit_limit_gtc': {
              'base_size': '0.01',
              'limit_price': '50000',
              'post_only': false,
            },
          },
          'side': 'BUY',
          'client_order_id': 'client-1',
          'status': entry.key,
          'time_in_force': 'GOOD_UNTIL_CANCELLED',
          'created_time': '2024-05-31T09:59:59Z',
          'order_type': 'LIMIT',
        });

        expect(order.status, entry.value);
        expect(order.toCBJson()['status'], entry.key);
        expect(Order.fromJson(order.toJson()).status, entry.value);
      }
    });
  });

  group('OrderStatus', () {
    test('round-trips every documented Coinbase status value', () {
      expect(OrderStatus.values.map((e) => e.toCB()), [
        'UNKNOWN_ORDER_STATUS',
        'OPEN',
        'FILLED',
        'CANCELLED',
        'EXPIRED',
        'FAILED',
        'PENDING',
        'QUEUED',
        'CANCEL_QUEUED',
        'EDIT_QUEUED',
      ]);

      for (final status in OrderStatus.values) {
        expect(OrderStatus.fromCB(status.toCB()), status);
      }
      expect(OrderStatus.fromCB('QUEUED'), OrderStatus.queued);
      expect(OrderStatus.fromCB('CANCEL_QUEUED'), OrderStatus.cancelQueued);
      expect(OrderStatus.fromCB('EDIT_QUEUED'), OrderStatus.editQueued);
    });

    test('maps null and unrecognised strings to unknownOrderStatus', () {
      expect(OrderStatus.fromCB(null), OrderStatus.unknownOrderStatus);
      expect(OrderStatus.fromCB(''), OrderStatus.unknownOrderStatus);
      expect(
          OrderStatus.fromCB('SOMETHING_NEW'), OrderStatus.unknownOrderStatus);
    });

    test('isActive is true only for live and queued statuses', () {
      const activeStatuses = {
        OrderStatus.open,
        OrderStatus.pending,
        OrderStatus.queued,
        OrderStatus.cancelQueued,
        OrderStatus.editQueued,
      };
      const inactiveStatuses = {
        OrderStatus.filled,
        OrderStatus.cancelled,
        OrderStatus.expired,
        OrderStatus.failed,
        OrderStatus.unknownOrderStatus,
      };

      expect(activeStatuses.length + inactiveStatuses.length,
          OrderStatus.values.length);

      for (final status in activeStatuses) {
        expect(status.isActive, isTrue, reason: '$status should be active');
      }
      for (final status in inactiveStatuses) {
        expect(status.isActive, isFalse, reason: '$status should be inactive');
      }
    });
  });

  group('DisplayedOrderConfig and EquityOrderMetadata', () {
    test('DisplayedOrderConfig round-trips every documented Coinbase value',
        () {
      expect(DisplayedOrderConfig.values.map((e) => e.toCB()), [
        'UNKNOWN_DISPLAYED_ORDER_CONFIG',
        'INSTANT_GFD',
        'LIMIT_GFD',
        'LIMIT_GTC',
        'MARKET_GFD',
        'EXERCISE_GFD',
      ]);

      for (final config in DisplayedOrderConfig.values) {
        expect(DisplayedOrderConfig.fromCB(config.toCB()), config);
      }
      expect(DisplayedOrderConfig.fromCB(null), DisplayedOrderConfig.unknown);
      expect(DisplayedOrderConfig.fromCB(''), DisplayedOrderConfig.unknown);
      expect(DisplayedOrderConfig.fromCB('NEW_CONFIG'),
          DisplayedOrderConfig.unknown);
    });

    test('EquityOrderMetadata parses, serializes, and formats toString', () {
      final metadata = EquityOrderMetadata.fromCBJson({
        'equity_trading_session': 'EQUITY_TRADING_SESSION_AFTER_HOURS',
        'displayed_order_config': 'LIMIT_GTC',
      });

      expect(metadata.equityTradingSession, EquityTradingSession.afterHours);
      expect(metadata.displayedOrderConfig, DisplayedOrderConfig.limitGtc);
      expect(metadata.toCBJson(), {
        'equity_trading_session': 'EQUITY_TRADING_SESSION_AFTER_HOURS',
        'displayed_order_config': 'LIMIT_GTC',
      });

      final roundTripped = EquityOrderMetadata.fromJson(metadata.toJson());
      expect(
          roundTripped.equityTradingSession, EquityTradingSession.afterHours);
      expect(roundTripped.displayedOrderConfig, DisplayedOrderConfig.limitGtc);

      expect(metadata.toString(),
          contains('equityTradingSession=EquityTradingSession.afterHours'));
      expect(metadata.toString(),
          contains('displayedOrderConfig=DisplayedOrderConfig.limitGtc'));
    });

    test('EquityOrderMetadata omits unset fields during serialization', () {
      const empty = EquityOrderMetadata();
      expect(empty.toCBJson(), isEmpty);
      expect(empty.toJson(), isEmpty);

      const sessionOnly = EquityOrderMetadata(
        equityTradingSession: EquityTradingSession.normal,
      );
      expect(sessionOnly.toCBJson(), {
        'equity_trading_session': 'EQUITY_TRADING_SESSION_NORMAL',
      });
      expect(sessionOnly.toJson(), {
        'equityTradingSession': 'EQUITY_TRADING_SESSION_NORMAL',
      });
    });

    test('Order parses and round-trips equity order fields', () {
      final order = Order.fromCBJson({
        'order_id': 'equity-order-1',
        'product_id':
            'ec78ee42e2d0c969366fc2540fd2f49f0e8d2b8a8ad258417a814287eb8a2994',
        'user_id': 'user-1',
        'order_configuration': {
          'limit_limit_gtc': {
            'base_size': '2',
            'limit_price': '200.50',
            'post_only': false,
          },
        },
        'side': 'BUY',
        'client_order_id': 'equity-aapl-1',
        'status': 'OPEN',
        'time_in_force': 'GOOD_UNTIL_CANCELLED',
        'created_time': '2026-11-29T14:30:00Z',
        'order_type': 'LIMIT',
        'product_type': 'EQUITY',
        'displayed_order_config': 'LIMIT_GTC',
        'equity_trading_session': 'EQUITY_TRADING_SESSION_AFTER_HOURS',
      });

      expect(order.productType, ProductType.equity);
      expect(order.displayedOrderConfig, DisplayedOrderConfig.limitGtc);
      expect(order.equityTradingSession, EquityTradingSession.afterHours);

      final cbJson = order.toCBJson();
      expect(cbJson['displayed_order_config'], 'LIMIT_GTC');
      expect(cbJson['equity_trading_session'],
          'EQUITY_TRADING_SESSION_AFTER_HOURS');

      final roundTripped = Order.fromJson(order.toJson());
      expect(roundTripped.displayedOrderConfig, DisplayedOrderConfig.limitGtc);
      expect(
          roundTripped.equityTradingSession, EquityTradingSession.afterHours);
      expect(order.toString(),
          contains('displayedOrderConfig=DisplayedOrderConfig.limitGtc'));
      expect(order.toString(),
          contains('equityTradingSession=EquityTradingSession.afterHours'));
    });

    test('Order omits equity fields when absent on non-equity orders', () {
      final order = Order.fromCBJson({
        'order_id': 'spot-order-1',
        'product_id': 'BTC-USD',
        'user_id': 'user-1',
        'order_configuration': {
          'market_market_ioc': {'quote_size': '10.00'},
        },
        'side': 'BUY',
        'client_order_id': 'spot-1',
        'status': 'FILLED',
        'time_in_force': 'IMMEDIATE_OR_CANCEL',
        'created_time': '2026-11-29T14:30:00Z',
        'order_type': 'MARKET',
        'product_type': 'SPOT',
      });

      expect(order.displayedOrderConfig, isNull);
      expect(order.equityTradingSession, isNull);
      expect(order.toCBJson().containsKey('displayed_order_config'), isFalse);
      expect(order.toCBJson().containsKey('equity_trading_session'), isFalse);
      expect(order.toJson().containsKey('displayedOrderConfig'), isFalse);
      expect(order.toJson().containsKey('equityTradingSession'), isFalse);
    });
  });
}
