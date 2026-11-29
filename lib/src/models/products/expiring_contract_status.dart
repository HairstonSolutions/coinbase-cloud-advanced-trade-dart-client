/// The expiring contract status of a product.
enum ExpiringContractStatus {
  /// An unknown expiring contract status.
  unknown('UNKNOWN_EXPIRING_CONTRACT_STATUS'),

  /// Unexpired status.
  unexpired('STATUS_UNEXPIRED'),

  /// Expired status.
  expired('STATUS_EXPIRED'),

  /// All statuses.
  all('STATUS_ALL');

  const ExpiringContractStatus(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts an ExpiringContractStatus to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates an ExpiringContractStatus from a Coinbase string.
  ///
  /// Returns [ExpiringContractStatus.unknown] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static ExpiringContractStatus fromCB(String? cb) {
    if (cb == null) return ExpiringContractStatus.unknown;
    return ExpiringContractStatus.values.firstWhere((e) => e.value == cb,
        orElse: () => ExpiringContractStatus.unknown);
  }
}
