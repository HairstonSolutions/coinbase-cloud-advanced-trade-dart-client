import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/src/models/candle.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/coinbase_http_options.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/credential.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/error.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/product_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/page.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product_book.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/contract_expiry_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/expiring_contract_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/futures_underlying_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/products_sort_order.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/rest/products/list_products.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/network.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/pagination.dart';
import 'package:http/http.dart' as http;

/// Gets a single page of products.
///
/// GET /v3/brokerage/products
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/list-products
///
/// This function makes a GET request to the /products endpoint of the Coinbase
/// Advanced Trade API and returns one page of results. Pass [Page.nextCursor]
/// back as [cursor] to request the next page, or use [getProductsAuthorized]
/// to follow every page.
///
/// [limit] - The number of products to return.
/// [offset] - The number of products to skip before returning.
/// [productType] - The product type to filter by. Coinbase returns only
/// [ProductType.spot] products when this is omitted.
/// [productIds] - The trading pairs to filter by (e.g. 'BTC-USD'). Sent as a
/// repeated `product_ids` query parameter.
/// [contractExpiryType] - The contract expiry type to filter by. Only
/// applicable when [productType] is [ProductType.future].
/// [expiringContractStatus] - The expiring contract status to filter by.
/// Coinbase defaults to [ExpiringContractStatus.unexpired].
/// [getTradabilityStatus] - Whether to populate [Product.viewOnly] with the
/// product's tradability status. Only enabled for SPOT products.
/// [getAllProducts] - If true, return products of every product type,
/// including expired futures contracts.
/// [productsSortOrder] - The order to return products in. Coinbase defaults
/// to 24h volume descending.
/// [cursor] - The cursor of the page to return, from a previous
/// [Page.nextCursor].
/// [futuresUnderlyingType] - The futures underlying type to filter by. Only
/// applicable when [productType] is [ProductType.future].
/// [userCountryCode] - The user's country code, used for differentiated
/// product display names.
/// [expired] - If true, return recently expired instruments instead of active
/// ones. Only applicable to the DERIBIT venue.
/// [credential] - The user's API credentials.
/// [options] - Optional HTTP options such as a custom base URL, timeout,
/// and http client.
/// [isSandbox] - Whether to use the sandbox environment.
///
/// Returns a [Page] of [Product] objects.
///
/// Throws a [CoinbaseException] for any non-200 response.
Future<Page<Product>> getProductsPageAuthorized(
    {int? limit,
    int? offset,
    ProductType? productType,
    List<String>? productIds,
    ContractExpiryType? contractExpiryType,
    ExpiringContractStatus? expiringContractStatus,
    bool? getTradabilityStatus,
    bool? getAllProducts,
    ProductsSortOrder? productsSortOrder,
    String? cursor,
    FuturesUnderlyingType? futuresUnderlyingType,
    String? userCountryCode,
    bool? expired,
    http.Client? client,
    CoinbaseHttpOptions? options,
    required Credential credential,
    bool isSandbox = false}) async {
  Map<String, dynamic> queryParameters = listProductsQueryParameters(
      limit: limit,
      offset: offset,
      productType: productType,
      productIds: productIds,
      contractExpiryType: contractExpiryType,
      expiringContractStatus: expiringContractStatus,
      getTradabilityStatus: getTradabilityStatus,
      getAllProducts: getAllProducts,
      productsSortOrder: productsSortOrder,
      cursor: cursor,
      futuresUnderlyingType: futuresUnderlyingType,
      userCountryCode: userCountryCode,
      expired: expired);

  http.Response response = await getAuthorized('/products',
      queryParameters: queryParameters,
      client: client,
      options: options,
      credential: credential,
      isSandbox: isSandbox);

  if (response.statusCode == 200) {
    return parseProductsPage(response.body);
  } else {
    throw CoinbaseException(
        'Failed to get products', response.statusCode, response.body);
  }
}

/// Gets a list of products, following every page.
///
/// GET /v3/brokerage/products
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/list-products
///
/// This function calls [getProductsPageAuthorized] until the response reports
/// no further pages, and returns the products from every page. [limit] is the
/// page size. Pagination stops when `has_next` is false, the next cursor is
/// empty, or the next cursor repeats the current one.
///
/// See [getProductsPageAuthorized] for a description of each filter.
///
/// Returns a list of [Product] objects.
///
/// Throws a [CoinbaseException] for any non-200 response.
Future<List<Product>> getProductsAuthorized(
    {int? limit,
    int? offset,
    ProductType? productType,
    List<String>? productIds,
    ContractExpiryType? contractExpiryType,
    ExpiringContractStatus? expiringContractStatus,
    bool? getTradabilityStatus,
    bool? getAllProducts,
    ProductsSortOrder? productsSortOrder,
    String? cursor,
    FuturesUnderlyingType? futuresUnderlyingType,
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

/// Gets a single product by product ID.
///
/// GET /v3/brokerage/products/{product_id}
/// https://docs.cdp.coinbase.com/api-reference/advanced-trade-api/rest-api/products/get-product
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
