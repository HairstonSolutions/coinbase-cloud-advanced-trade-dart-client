/// The contract expiry type of a product.
enum ContractExpiryType {
  /// An unknown contract expiry type.
  unknown('UNKNOWN_CONTRACT_EXPIRY_TYPE'),

  /// An expiring contract.
  expiring('EXPIRING'),

  /// A perpetual contract.
  perpetual('PERPETUAL');

  const ContractExpiryType(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts a ContractExpiryType to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates a ContractExpiryType from a Coinbase string.
  ///
  /// Returns [ContractExpiryType.unknown] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static ContractExpiryType fromCB(String? cb) {
    if (cb == null) return ContractExpiryType.unknown;
    return ContractExpiryType.values.firstWhere((e) => e.value == cb,
        orElse: () => ContractExpiryType.unknown);
  }
}
