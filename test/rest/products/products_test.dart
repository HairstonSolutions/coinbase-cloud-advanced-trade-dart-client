import 'package:coinbase_cloud_advanced_trade_client/src/models/error.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/rest/products/products.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/network.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';

import '../../mocks.mocks.dart';
import '../../test_constants.dart' as constants;
import '../../test_helpers.dart';
import '../../tools.dart';

void main() {
  final Logger logger = setupLogger('products_test');

  group('Test Get Products using MockClient', () {
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
    });

    test('Get a list of products', () async {
      final String mockResponse =
          await getJsonFromFile('rest/products/get_products_authorized.json');

      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      List<Product?> products = await getProductsAuthorized(
          client: mockClient, credential: constants.credentials);

      expect(products, isNotNull);
      expect(products.length, 1);
      expect(products[0]?.productId, "BTC-USD");
    });

    test('Get a list of products with pagination', () async {
      final String mockResponsePage1 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_1.json');
      final String mockResponsePage2 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_2.json');

      int requestCount = 0;
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        requestCount++;
        final uri = invocation.positionalArguments[0] as Uri;
        if (requestCount == 1) {
          expect(uri.queryParameters['limit'], '1');
          return http.Response(mockResponsePage1, 200);
        } else {
          expect(uri.queryParameters['cursor'], 'next_cursor_page_1');
          return http.Response(mockResponsePage2, 200);
        }
      });

      List<Product?> products = await getProductsAuthorized(
          limit: 1, client: mockClient, credential: constants.credentials);

      expect(products, isNotNull);
      expect(products.length, 2);
      expect(products[0]?.productId, "BTC-USD");
      expect(products[1]?.productId, "ETH-USD");
      expect(requestCount, 2);
    });

    test('Get a list of products with filters', () async {
      final String mockResponse =
          await getJsonFromFile('rest/products/get_products_authorized.json');

      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        final uri = invocation.positionalArguments[0] as Uri;
        expect(uri.queryParameters['product_type'], 'SPOT');
        expect(uri.queryParameters['contract_expiry_type'], 'EXPIRING');
        expect(uri.queryParameters['expiring_contract_status'],
            'STATUS_UNEXPIRED');
        expect(uri.queryParametersAll['product_ids'], ['BTC-USD', 'ETH-USD']);
        expect(uri.queryParameters['get_tradability_status'], 'true');
        expect(uri.queryParameters['get_all_products'], 'false');
        expect(uri.queryParameters['products_sort_order'],
            'PRODUCTS_SORT_ORDER_VOLUME_24H_DESCENDING');
        expect(uri.queryParameters['futures_underlying_type'],
            'FUTURES_UNDERLYING_TYPE_SPOT');
        expect(uri.queryParameters['user_country_code'], 'US');
        expect(uri.queryParameters['expired'], 'true');
        return http.Response(mockResponse, 200);
      });

      await getProductsPageAuthorized(
          productType: 'SPOT',
          contractExpiryType: 'EXPIRING',
          expiringContractStatus: 'STATUS_UNEXPIRED',
          productIds: ['BTC-USD', 'ETH-USD'],
          getTradabilityStatus: true,
          getAllProducts: false,
          productsSortOrder: 'PRODUCTS_SORT_ORDER_VOLUME_24H_DESCENDING',
          futuresUnderlyingType: 'FUTURES_UNDERLYING_TYPE_SPOT',
          userCountryCode: 'US',
          expired: true,
          client: mockClient,
          credential: constants.credentials);
    });
    test('Get a single product by ID', () async {
      final String mockResponse =
          await getJsonFromFile('rest/products/get_product_authorized.json');

      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      Product? product = await getProductAuthorized(
          productId: "BTC-USD",
          client: mockClient,
          credential: constants.credentials);

      expect(product, isNotNull);
      expect(product?.productId, "BTC-USD");
    });

    test('Get a single product by ID that is not found', () async {
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response('{"error":"NOT_FOUND"}', 404));

      Product? product = await getProductAuthorized(
          productId: "NOT-A-PRODUCT",
          client: mockClient,
          credential: constants.credentials);

      expect(product, isNull);
    });

    test('Get a single product throws on a server error', () async {
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response('{"error":"INTERNAL"}', 500));

      expect(
          () async => await getProductAuthorized(
              productId: "BTC-USD",
              client: mockClient,
              credential: constants.credentials),
          throwsA(isA<CoinbaseException>()
              .having((e) => e.statusCode, 'statusCode', 500)));
    });
  });

  group('Test Get Products Requests to Coinbase AT API', skip: constants.ciSkip,
      () {
    test('Authorized Get Products', () async {
      String requestPath = '/products';
      var response = await getAuthorized(requestPath,
          credential: constants.credentials, isSandbox: false);
      var url = response.request?.url.toString();
      logger.info('Response Code: ${response.statusCode} to URL: $url');
      logger.info('Response body: ${response.body} to URL: $url');

      expect(response.statusCode == 200, isTrue);

      expect(true, isTrue);
    });

    test('Authorized Get Products', () async {
      List<Product?> products = await getProductsAuthorized(
          credential: constants.credentials, isSandbox: false);
      logger.info('Products: $products');
      expect(products.isNotEmpty, true);
    });

    test('Get Product by Product ID', () async {
      String productId = 'ETH-USD';
      Product? product = await getProductAuthorized(
          productId: productId,
          credential: constants.credentials,
          isSandbox: false);

      logger.info('Product : $product');
      expect(product?.productId, productId);
    });

    test('Get Product by Product ID with getTradabilityStatus', () async {
      String productId = 'ETH-USD';
      Product? product = await getProductAuthorized(
          productId: productId,
          getTradabilityStatus: true,
          credential: constants.credentials,
          isSandbox: false);

      logger.info('Product : $product');
      expect(product?.productId, productId);
      expect(product?.viewOnly, isNotNull);
    });

    test('Get Product by Product ID II', () async {
      List<Product?> originProducts = await getProductsAuthorized(
          credential: constants.credentials, isSandbox: false);

      String? productId = originProducts.first?.productId;
      Product? product = await getProductAuthorized(
          productId: productId,
          credential: constants.credentials,
          isSandbox: false);

      logger.info('Product : $product');
      expect(product?.productId, productId);
    });
  });
}
