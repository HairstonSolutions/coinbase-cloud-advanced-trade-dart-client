import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/src/models/candle.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/coinbase_http_options.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/credential.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/error.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/page.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product_book.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/network.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/pagination.dart';
import 'package:http/http.dart' as http;

/// Gets a list of products.
///
/// GET /v3/brokerage/products
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/list-products
///
/// This function makes a GET request to the /products endpoint of the Coinbase
/// Advanced Trade API.
///
/// [limit] - A limit on the number of products to be returned.
/// [offset] - An optional offset for pagination.
/// [productType] - An optional product type to filter by.
/// [productIds] - A list of trading pairs to filter by.
/// [contractExpiryType] - An optional contract expiry type to filter by.
/// [expiringContractStatus] - An optional expiring contract status to filter by.
/// [getTradabilityStatus] - Whether to get tradability status.
/// [getAllProducts] - Whether to get all products.
/// [productsSortOrder] - Sort order.
/// [cursor] - Cursor for pagination.
/// [futuresUnderlyingType] - Filter by futures underlying type.
/// [userCountryCode] - User's country code.
/// [expired] - Return recently expired instruments.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a [Page] of [Product] objects.
Future<Page<Product>> getProductsPageAuthorized(
    {int? limit,
    int? offset,
    String? productType,
    List<String>? productIds,
    String? contractExpiryType,
    String? expiringContractStatus,
    bool? getTradabilityStatus,
    bool? getAllProducts,
    String? productsSortOrder,
    String? cursor,
    String? futuresUnderlyingType,
    String? userCountryCode,
    bool? expired,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  List<Product> products = [];
  Map<String, dynamic> queryParameters = {
    if (limit != null) 'limit': '$limit',
    if (offset != null) 'offset': '$offset',
    if (productType != null) 'product_type': productType,
    if (productIds != null && productIds.isNotEmpty) 'product_ids': productIds,
    if (contractExpiryType != null) 'contract_expiry_type': contractExpiryType,
    if (expiringContractStatus != null)
      'expiring_contract_status': expiringContractStatus,
    if (getTradabilityStatus != null)
      'get_tradability_status': '$getTradabilityStatus',
    if (getAllProducts != null) 'get_all_products': '$getAllProducts',
    if (productsSortOrder != null) 'products_sort_order': productsSortOrder,
    if (cursor != null) 'cursor': cursor,
    if (futuresUnderlyingType != null)
      'futures_underlying_type': futuresUnderlyingType,
    if (userCountryCode != null) 'user_country_code': userCountryCode,
    if (expired != null) 'expired': '$expired',
  };

  http.Response response = await getAuthorized('/products',
      queryParameters: queryParameters,
      client: client,
      options: options,
      credential: credential,
      isSandbox: isSandbox);

  if (response.statusCode == 200) {
    String data = response.body;
    var jsonResponse = jsonDecode(data);
    var jsonProducts = jsonResponse['products'];

    // Attempt to read next_cursor and has_next from the pagination block if present,
    // otherwise fallback to how they are passed in some Coinbase endpoints.
    String? jsonCursor;
    bool hasNext = false;

    if (jsonResponse['pagination'] != null) {
      jsonCursor = jsonResponse['pagination']['next_cursor'];
      hasNext = jsonResponse['pagination']['has_next'] ?? false;
    } else {
      jsonCursor = jsonResponse['cursor'];
      hasNext = jsonResponse['has_next'] ?? false;
    }

    for (var jsonObject in jsonProducts) {
      products.add(Product.fromCBJson(jsonObject));
    }

    return Page<Product>(
      items: products,
      nextCursor: jsonCursor,
      hasNext: hasNext,
    );
  } else {
    throw CoinbaseException(
        'Failed to get products', response.statusCode, response.body);
  }
}

/// Gets a list of products.
///
/// GET /v3/brokerage/products
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/list-products
///
/// This function makes a GET request to the /products endpoint of the Coinbase
/// Advanced Trade API. It follows paginated responses and returns all items.
///
/// [limit] - A limit on the number of products to be returned per page.
/// [offset] - An optional offset for pagination.
/// [productType] - An optional product type to filter by.
/// [productIds] - A list of trading pairs to filter by.
/// [contractExpiryType] - An optional contract expiry type to filter by.
/// [expiringContractStatus] - An optional expiring contract status to filter by.
/// [getTradabilityStatus] - Whether to get tradability status.
/// [getAllProducts] - Whether to get all products.
/// [productsSortOrder] - Sort order.
/// [cursor] - Cursor for pagination.
/// [futuresUnderlyingType] - Filter by futures underlying type.
/// [userCountryCode] - User's country code.
/// [expired] - Return recently expired instruments.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a list of [Product] objects.
Future<List<Product>> getProductsAuthorized(
    {int? limit,
    int? offset,
    String? productType,
    List<String>? productIds,
    String? contractExpiryType,
    String? expiringContractStatus,
    bool? getTradabilityStatus,
    bool? getAllProducts,
    String? productsSortOrder,
    String? cursor,
    String? futuresUnderlyingType,
    String? userCountryCode,
    bool? expired,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  List<Product> products = [];
  String? currentCursor = cursor;

  while (true) {
    Page<Product> page = await getProductsPageAuthorized(
        limit: limit,
        offset: offset,
        productType: productType,
        productIds: productIds,
        contractExpiryType: contractExpiryType,
        expiringContractStatus: expiringContractStatus,
        getTradabilityStatus: getTradabilityStatus,
        getAllProducts: getAllProducts,
        productsSortOrder: productsSortOrder,
        cursor: currentCursor,
        futuresUnderlyingType: futuresUnderlyingType,
        userCountryCode: userCountryCode,
        expired: expired,
        client: client,
        options: options,
        credential: credential,
        isSandbox: isSandbox);

    products.addAll(page.items);

    String? nextCursor = nextPageCursor(page, currentCursor);
    if (nextCursor == null) {
      break;
    }
    currentCursor = nextCursor;
  }

  return products;
}

///
/// This function makes a GET request to the /products/{product_id} endpoint of
/// the Coinbase Advanced Trade API.
///
/// [productId] - The ID of the product to be returned.
/// [getTradabilityStatus] - An optional flag to get the tradability status.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a [Product] object, or null if the API responds with a 404 for the
/// given product ID.
///
/// Throws a [CoinbaseException] for any other non-200 response.
Future<Product?> getProductAuthorized(
    {required String? productId,
    bool? getTradabilityStatus,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  Map<String, String> queryParameters = {
    if (getTradabilityStatus != null)
      'get_tradability_status': '$getTradabilityStatus',
  };

  http.Response response = await getAuthorized('/products/$productId',
      queryParameters: queryParameters,
      client: client,
      options: options,
      credential: credential,
      isSandbox: isSandbox);

  if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);

    return Product.fromCBJson(jsonResponse);
  } else if (response.statusCode == 404) {
    return null;
  } else {
    throw CoinbaseException(
        'Failed to get product', response.statusCode, response.body);
  }
}

/// Gets product candles.
///
/// GET /v3/brokerage/products/{product_id}/candles
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/get-product-candles
///
/// This function makes a GET request to the /products/{product_id}/candles endpoint of
/// the Coinbase Advanced Trade API.
///
/// [productId] - The ID of the product to be returned.
/// [start] - A start time for the candles.
/// [end] - A end time for the candles.
/// [granularity] - The granularity of the candles.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a list of [Candle] objects.
Future<List<Candle>> getProductCandlesAuthorized(
    {required String productId,
    required String start,
    required String end,
    required String granularity,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  List<Candle> candles = [];
  Map<String, String> queryParameters = {
    'start': start,
    'end': end,
    'granularity': granularity,
  };

  http.Response response = await getAuthorized('/products/$productId/candles',
      queryParameters: queryParameters,
      client: client,
      options: options,
      credential: credential,
      isSandbox: isSandbox);

  if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);
    var jsonCandles = jsonResponse['candles'];

    for (var jsonObject in jsonCandles) {
      candles.add(Candle.fromJson(jsonObject));
    }
  } else {
    throw CoinbaseException(
        'Failed to get product candles', response.statusCode, response.body);
  }
  return candles;
}

/// Gets a product book.
///
/// GET /v3/brokerage/product_book
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/get-product-book
///
/// This function makes a GET request to the /product_book endpoint of
/// the Coinbase Advanced Trade API.
///
/// [productId] - The ID of the product to be returned.
/// [limit] - A limit for the number of products to be returned.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a [ProductBook] object, or null if no product book is found for the
/// given product ID.
Future<ProductBook?> getProductBookAuthorized(
    {required String productId,
    int? limit,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  Map<String, String> queryParameters = {
    'product_id': productId,
    if (limit != null) 'limit': '$limit',
  };

  http.Response response = await getAuthorized('/product_book',
      queryParameters: queryParameters,
      client: client,
      options: options,
      credential: credential,
      isSandbox: isSandbox);

  if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);

    return ProductBook.fromJson(jsonResponse);
  } else {
    throw CoinbaseException(
        'Failed to get product book', response.statusCode, response.body);
  }
}

/// Gets the best bid and ask for a list of products.
///
/// GET /v3/brokerage/best_bid_ask
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/get-best-bid-ask
///
/// This function makes a GET request to the /best_bid_ask endpoint of
/// the Coinbase Advanced Trade API.
///
/// [productIds] - A list of product IDs to return the best bid and ask for.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a list of [ProductBook] objects.
Future<List<ProductBook>> getBestBidAsk(
    {required List<String> productIds,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  List<ProductBook> productBooks = [];
  Map<String, dynamic> multiQueryParameters = {
    'product_ids': productIds,
  };

  http.Response response = await getAuthorized('/best_bid_ask',
      queryParameters: multiQueryParameters,
      client: client,
      options: options,
      credential: credential,
      isSandbox: isSandbox);

  if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);
    var jsonPricebooks = jsonResponse['pricebooks'];

    productBooks = (jsonPricebooks as List)
        .map((jsonObject) => ProductBook.fromMap(jsonObject))
        .toList();
  } else {
    throw CoinbaseException(
        'Failed to get best bid/ask', response.statusCode, response.body);
  }
  return productBooks;
}
