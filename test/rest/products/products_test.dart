import 'package:coinbase_cloud_advanced_trade_client/src/models/error.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/product_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/page.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/contract_expiry_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/expiring_contract_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/futures_underlying_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/products_sort_order.dart';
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

    test('Get a list of products follows every page', () async {
      final String mockResponsePage1 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_1.json');
      final String mockResponsePage2 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_2.json');

      final List<Uri> requested = [];
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        final uri = invocation.positionalArguments[0] as Uri;
        requested.add(uri);
        return http.Response(
            requested.length == 1 ? mockResponsePage1 : mockResponsePage2, 200);
      });

      List<Product> products = await getProductsAuthorized(
          limit: 1, client: mockClient, credential: constants.credentials);

      expect(products.map((p) => p.productId), ['BTC-USD', 'ETH-USD']);
      expect(requested, hasLength(2));
      expect(requested[0].queryParameters['limit'], '1');
      expect(requested[0].queryParameters.containsKey('cursor'), isFalse);
      expect(requested[1].queryParameters['limit'], '1');
      expect(requested[1].queryParameters['cursor'], 'next_cursor_page_1');
    });

    test('Get a list of products stops when the cursor repeats', () async {
      final String mockResponsePage1 = await getJsonFromFile(
          'rest/products/get_products_authorized_page_1.json');

      int requestCount = 0;
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async {
        requestCount++;
        return http.Response(mockResponsePage1, 200);
      });

      List<Product> products = await getProductsAuthorized(
          cursor: 'next_cursor_page_1',
          client: mockClient,
          credential: constants.credentials);

      expect(products, hasLength(1));
      expect(requestCount, 1);
    });

    test('Get a page of products', () async {
      final String mockResponse = await getJsonFromFile(
          'rest/products/get_products_authorized_page_1.json');

      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response(mockResponse, 200));

      Page<Product> page = await getProductsPageAuthorized(
          limit: 1, client: mockClient, credential: constants.credentials);

      expect(page.items, hasLength(1));
      expect(page.items.first.productId, 'BTC-USD');
      expect(page.nextCursor, 'next_cursor_page_1');
      expect(page.hasNext, isTrue);
    });

    test('Get a page of products sends every filter', () async {
      final String mockResponse =
          await getJsonFromFile('rest/products/get_products_authorized.json');

      late Uri requested;
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        requested = invocation.positionalArguments[0] as Uri;
        return http.Response(mockResponse, 200);
      });

      Page<Product> page = await getProductsPageAuthorized(
          limit: 25,
          offset: 5,
          productType: ProductType.future,
          productIds: ['BTC-USD', 'ETH-USD'],
          contractExpiryType: ContractExpiryType.expiring,
          expiringContractStatus: ExpiringContractStatus.unexpired,
          getTradabilityStatus: true,
          getAllProducts: false,
          productsSortOrder: ProductsSortOrder.volume24hDescending,
          cursor: 'abc',
          futuresUnderlyingType: FuturesUnderlyingType.spot,
          userCountryCode: 'US',
          expired: true,
          client: mockClient,
          credential: constants.credentials);

      expect(requested.path, '/api/v3/brokerage/products');
      expect(requested.queryParametersAll, {
        'limit': ['25'],
        'offset': ['5'],
        'product_type': ['FUTURE'],
        'product_ids': ['BTC-USD', 'ETH-USD'],
        'contract_expiry_type': ['EXPIRING'],
        'expiring_contract_status': ['STATUS_UNEXPIRED'],
        'get_tradability_status': ['true'],
        'get_all_products': ['false'],
        'products_sort_order': ['PRODUCTS_SORT_ORDER_VOLUME_24H_DESCENDING'],
        'cursor': ['abc'],
        'futures_underlying_type': ['FUTURES_UNDERLYING_TYPE_SPOT'],
        'user_country_code': ['US'],
        'expired': ['true'],
      });
      expect(page.items.first.productId, 'BTC-USD');
      expect(page.hasNext, isFalse);
    });

    test('Get a page of products sends no query when no filter is set',
        () async {
      final String mockResponse =
          await getJsonFromFile('rest/products/get_products_authorized.json');

      late Uri requested;
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((invocation) async {
        requested = invocation.positionalArguments[0] as Uri;
        return http.Response(mockResponse, 200);
      });

      await getProductsPageAuthorized(
          productIds: [],
          client: mockClient,
          credential: constants.credentials);

      expect(requested.queryParametersAll, isEmpty);
    });

    test('Get a list of products throws on a server error', () async {
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => http.Response('{"error":"INTERNAL"}', 500));

      expect(
          () async => await getProductsAuthorized(
              client: mockClient, credential: constants.credentials),
          throwsA(isA<CoinbaseException>()
              .having((e) => e.statusCode, 'statusCode', 500)));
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

    test('Authorized Get Products Page with filters', () async {
      Page<Product> page = await getProductsPageAuthorized(
          limit: 5,
          productType: ProductType.spot,
          productsSortOrder: ProductsSortOrder.volume24hDescending,
          getTradabilityStatus: true,
          credential: constants.credentials,
          isSandbox: false);

      logger.info('Products Page: $page');
      expect(page.items, isNotEmpty);
      expect(page.items.length, lessThanOrEqualTo(5));
    });

    test('Authorized Get Products filtered by product IDs', () async {
      List<Product> products = await getProductsAuthorized(
          productIds: ['BTC-USD', 'ETH-USD'],
          credential: constants.credentials,
          isSandbox: false);

      logger.info('Products: $products');
      expect(products.map((p) => p.productId).toSet(), {'BTC-USD', 'ETH-USD'});
    });

    test('Authorized Get Products Page filtered by EQUITY', () async {
      Page<Product> page = await getProductsPageAuthorized(
          limit: 1,
          productType: ProductType.equity,
          credential: constants.credentials,
          isSandbox: false);

      logger.info('Equity Products Page: $page');
      for (final product in page.items) {
        logger.info('Equity Product Details: ${product.equityProductDetails}');
      }

      expect(page.items, isNotEmpty);
      expect(page.items.first.productType, 'EQUITY');
      expect(page.items.first.equityProductDetails, isNotNull);
      expect(page.items.first.equityProductDetails!.ticker, isNotNull);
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
