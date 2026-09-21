/// The products sort order.
enum ProductsSortOrder {
  /// Undefined sort order.
  undefined('PRODUCTS_SORT_ORDER_UNDEFINED'),

  /// 24h volume descending.
  volume24hDescending('PRODUCTS_SORT_ORDER_VOLUME_24H_DESCENDING'),

  /// List time descending.
  listTimeDescending('PRODUCTS_SORT_ORDER_LIST_TIME_DESCENDING');

  const ProductsSortOrder(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts a ProductsSortOrder to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates a ProductsSortOrder from a Coinbase string.
  ///
  /// Returns [ProductsSortOrder.undefined] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static ProductsSortOrder fromCB(String? cb) {
    if (cb == null) return ProductsSortOrder.undefined;
    return ProductsSortOrder.values.firstWhere((e) => e.value == cb,
        orElse: () => ProductsSortOrder.undefined);
  }
}
