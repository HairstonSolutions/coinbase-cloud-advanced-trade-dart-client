import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/product_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/page.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/contract_expiry_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/expiring_contract_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/futures_underlying_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/products_sort_order.dart';

/// Builds the query parameters shared by List Products
/// (`GET /v3/brokerage/products`) and List Public Products
/// (`GET /v3/brokerage/market/products`).
///
/// Only parameters that were supplied are included. [productIds] is returned
/// as a list so it is sent as a repeated `product_ids` parameter, which is
/// how the API documents it (`explode: true`).
///
/// [getTradabilityStatus] is only accepted by the authenticated endpoint.
Map<String, dynamic> listProductsQueryParameters({
  int? limit,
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
}) {
  return {
    if (limit != null) 'limit': '$limit',
    if (offset != null) 'offset': '$offset',
    if (productType != null) 'product_type': productType.toCB(),
    if (productIds != null && productIds.isNotEmpty) 'product_ids': productIds,
    if (contractExpiryType != null)
      'contract_expiry_type': contractExpiryType.toCB(),
    if (expiringContractStatus != null)
      'expiring_contract_status': expiringContractStatus.toCB(),
    if (getTradabilityStatus != null)
      'get_tradability_status': '$getTradabilityStatus',
    if (getAllProducts != null) 'get_all_products': '$getAllProducts',
    if (productsSortOrder != null)
      'products_sort_order': productsSortOrder.toCB(),
    if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    if (futuresUnderlyingType != null)
      'futures_underlying_type': futuresUnderlyingType.toCB(),
    if (userCountryCode != null) 'user_country_code': userCountryCode,
    if (expired != null) 'expired': '$expired',
  };
}

/// Parses a List Products response body into a [Page] of [Product]s.
///
/// The cursor and `has_next` flag are read from the documented `pagination`
/// object. A response without one is treated as the last page.
Page<Product> parseProductsPage(String body) {
  Map<String, dynamic> jsonResponse = jsonDecode(body);
  List<dynamic> jsonProducts = jsonResponse['products'] ?? [];
  Map<String, dynamic>? pagination = jsonResponse['pagination'];

  return Page<Product>(
    items: jsonProducts.map((json) => Product.fromCBJson(json)).toList(),
    nextCursor: pagination?['next_cursor'],
    hasNext: pagination?['has_next'] ?? false,
  );
}
