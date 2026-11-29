/// The type of trading day for an equity venue.
enum EquityTradeDateType {
  /// Unspecified trade date type.
  unspecified('TRADE_DATE_TYPE_UNSPECIFIED'),

  /// A regular trading day.
  regular('TRADE_DATE_TYPE_REGULAR'),

  /// A trading day with an early close.
  earlyClose('TRADE_DATE_TYPE_EARLY_CLOSE'),

  /// A day when the market is fully closed (e.g. weekend or holiday).
  fullClose('TRADE_DATE_TYPE_FULL_CLOSE');

  const EquityTradeDateType(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts an [EquityTradeDateType] to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates an [EquityTradeDateType] from a Coinbase string.
  ///
  /// Returns [EquityTradeDateType.unspecified] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static EquityTradeDateType fromCB(String? cb) {
    if (cb == null) return EquityTradeDateType.unspecified;
    return EquityTradeDateType.values.firstWhere((e) => e.value == cb,
        orElse: () => EquityTradeDateType.unspecified);
  }
}
