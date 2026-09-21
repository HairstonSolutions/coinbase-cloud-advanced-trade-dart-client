#!/bin/bash
cat << 'INNER_EOF' > lib/src/models/orders/product_type.dart
/// The type of a product.
enum ProductType {
  /// An unknown product type.
  unknownProductType('UNKNOWN_PRODUCT_TYPE'),

  /// A spot product.
  spot('SPOT'),

  /// A future product.
  future('FUTURE'),

  /// An equity product.
  equity('EQUITY'),

  /// An option group.
  optionGroup('OPTION_GROUP'),

  /// A future group.
  futureGroup('FUTURE_GROUP');

  const ProductType(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts a ProductType to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates a ProductType from a Coinbase string.
  ///
  /// Returns [ProductType.unknownProductType] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static ProductType fromCB(String? cb) {
    if (cb == null) return ProductType.unknownProductType;
    return ProductType.values.firstWhere((e) => e.value == cb,
        orElse: () => ProductType.unknownProductType);
  }
}
INNER_EOF
