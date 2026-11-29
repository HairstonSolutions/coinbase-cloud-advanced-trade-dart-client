import 'package:coinbase_cloud_advanced_trade_client/src/models/error.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/product_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/page.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/contract_expiry_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/expiring_contract_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/futures_underlying_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/products_sort_order.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/ticker.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/rest/public/products.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:mockito/mockito.dart';
import 'package:decimal/decimal.dart';
import 'package:test/test.dart';

import '../../mocks.mocks.dart';
import '../../test_helpers.dart';
import '../../tools.dart';

const String testTicker =
    '{"trades":[{"trade_id":"testId","product_id":"BTC-USD","price":"100.00","size":"1","time":"2021-01-01T00:00:00Z","side":"BUY","bid":"99.99","ask":"100.01"}],"best_bid":"100.00","best_ask":"101.00"}';
const String testError = '{"error":"test error"}';
const Map<String, String> testHeader = {'Content-Type': 'application/json'};

void main() {
  final Logger logger = setupLogger('public_products_test');

  group('Public Products using Mocks', () {
    test('Get Product', () async {
      final client = MockClient();
      final String productJson =
          await getJsonFromFile('rest/public/get_product.json');

      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response(productJson, 200));

      final product = await getProduct(productId: 'BTC-USD', client: client);

      expect(product, isNotNull);
      expect(product!.productId, 'BTC-USD');
    });

    test('Get Product - Not Found returns null', () async {
      final client = MockClient();

      when(client.get(any, headers: anyNamed('headers'))).thenAnswer(
          (_) async => http.Response(testError, 404, headers: testHeader));

      final product =
          await getProduct(productId: 'NOT-A-PRODUCT', client: client);

      expect(product, isNull);
    });

    test('Get Product - Server error throws', () async {
      final client = MockClient();

      when(client.get(any, headers: anyNamed('headers'))).thenAnswer(
          (_) async => http.Response(testError, 500, headers: testHeader));

      expect(
          getProduct(productId: 'BTC-USD', client: client),
          throwsA(isA<CoinbaseException>()
              .having((e) => e.statusCode, 'statusCode', 500)));
    });

    test('Get Products', () async {
      final client = MockClient();
      final String productsJson =
          await getJsonFromFile('rest/public/get_products.json');

      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response(productsJson, 200));

      final products = await getProducts(client: client);

      expect(products, isNotNull);
      expect(products, isNotEmpty);
    });

    test('Get Products Page sends every filter', () async {
      final client = MockClient();
      final String productsJson =
          await getJsonFromFile('rest/public/get_products.json');

      late Uri requested;
      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        requested = invocation.positionalArguments[0] as Uri;
        return http.Response(productsJson, 200);
      });

      final Page<Product> page = await getProductsPage(
          limit: 10,
          offset: 2,
          productType: ProductType.future,
          productIds: ['BTC-USD', 'ETH-USD'],
          contractExpiryType: ContractExpiryType.perpetual,
          expiringContractStatus: ExpiringContractStatus.all,
          getAllProducts: true,
          productsSortOrder: ProductsSortOrder.listTimeDescending,
          cursor: 'abc',
          futuresUnderlyingType: FuturesUnderlyingType.commodityIndex,
          userCountryCode: 'US',
          expired: false,
          client: client);

      expect(requested.path, '/api/v3/brokerage/market/products');
      expect(requested.queryParametersAll, {
        'limit': ['10'],
        'offset': ['2'],
        'product_type': ['FUTURE'],
        'product_ids': ['BTC-USD', 'ETH-USD'],
        'contract_expiry_type': ['PERPETUAL'],
        'expiring_contract_status': ['STATUS_ALL'],
        'get_all_products': ['true'],
        'products_sort_order': ['PRODUCTS_SORT_ORDER_LIST_TIME_DESCENDING'],
        'cursor': ['abc'],
        'futures_underlying_type': ['FUTURES_UNDERLYING_TYPE_COMMOD_INDEX'],
        'user_country_code': ['US'],
        'expired': ['false'],
      });
      expect(page.items, isNotEmpty);
    });

    test('Get Products follows every page', () async {
      final client = MockClient();
      final String page1 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_1.json');
      final String page2 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_2.json');

      final List<Uri> requested = [];
      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        requested.add(invocation.positionalArguments[0] as Uri);
        return http.Response(requested.length == 1 ? page1 : page2, 200);
      });

      final products = await getProducts(limit: 1, client: client);

      expect(products.map((p) => p.productId), ['BTC-USD', 'ETH-USD']);
      expect(requested, hasLength(2));
      expect(requested[1].queryParameters['cursor'], 'next_cursor_page_1');
    });

    test('Get Products - Server error throws', () async {
      final client = MockClient();
      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response(testError, 500));

      expect(
          getProducts(client: client),
          throwsA(isA<CoinbaseException>()
              .having((e) => e.statusCode, 'statusCode', 500)));
    });

    test('Get Market Trades - Success', () async {
      final client = MockClient();
      final successResponse =
          http.Response(testTicker, 200, headers: testHeader);

      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => successResponse);

      Ticker? ticker =
          await getMarketTrades(productId: 'BTC-USD', limit: 1, client: client);

      expect(ticker, isNot(null));
      expect(ticker?.trades?[0].tradeId, equals('testId'));
      expect(ticker?.bestBid, equals(Decimal.parse('100.00')));
      expect(ticker?.bestAsk, equals(Decimal.parse('101.00')));
    });

    test('Get Market Trades - Failure', () async {
      final client = MockClient();
      final failureResponse =
          http.Response(testError, 404, headers: testHeader);

      when(client.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => failureResponse);

      final future =
          getMarketTrades(productId: 'BTC-USD', limit: 1, client: client);
      expect(
          future,
          throwsA(isA<CoinbaseException>()
              .having((e) => e.statusCode, 'statusCode', 404)));
    });
  });

  group('Public REST Tests Requests to Coinbase AT API Endpoints', () {
    test('Get Product', () async {
      final product = await getProduct(productId: 'BTC-USD');

      logger.info('Product: $product');

      expect(product, isNotNull);
      expect(product!.productId, 'BTC-USD');
    });

    test('Get Products', () async {
      final products = await getProducts();

      logger.info('Products: $products');

      expect(products, isNotNull);
      expect(products, isNotEmpty);
    });

    test('Get Products Page filtered by product IDs', () async {
      final Page<Product> page =
          await getProductsPage(productIds: ['BTC-USD', 'ETH-USD'], limit: 5);

      logger.info('Products Page: $page');

      expect(
          page.items.map((p) => p.productId).toSet(), {'BTC-USD', 'ETH-USD'});
    });

    test('Get Products Page filtered by EQUITY', () async {
      final Page<Product> page =
          await getProductsPage(productType: ProductType.equity, limit: 1);

      logger.info('Equity Products Page: $page');
      for (final product in page.items) {
        logger.info('Equity Product Details: ${product.equityProductDetails}');
      }

      expect(page.items, isNotEmpty);
      expect(page.items.first.productType, 'EQUITY');
      expect(page.items.first.equityProductDetails, isNotNull);
      expect(page.items.first.equityProductDetails!.ticker, isNotNull);
    });

    test('Get Market Trades', () async {
      Ticker? ticker = await getMarketTrades(productId: 'BTC-USD', limit: 1);

      logger.info('Ticker: $ticker');
      expect(ticker, isNot(null));
    });
  });
}
