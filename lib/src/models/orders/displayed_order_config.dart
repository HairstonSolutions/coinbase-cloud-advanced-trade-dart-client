/// Displayed order configuration encoding equity time-in-force instructions.
enum DisplayedOrderConfig {
  /// An unknown displayed order configuration.
  unknown('UNKNOWN_DISPLAYED_ORDER_CONFIG'),

  /// Legacy Simple Trade Good For Day configuration.
  instantGfd('INSTANT_GFD'),

  /// Good For Day for limit orders.
  limitGfd('LIMIT_GFD'),

  /// Good Till Cancelled for limit orders.
  limitGtc('LIMIT_GTC'),

  /// Good For Day for Advanced Trade market orders.
  marketGfd('MARKET_GFD'),

  /// Good For Day for equity option exercise orders.
  exerciseGfd('EXERCISE_GFD');

  const DisplayedOrderConfig(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts a [DisplayedOrderConfig] to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates a [DisplayedOrderConfig] from a Coinbase string.
  ///
  /// Returns [DisplayedOrderConfig.unknown] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static DisplayedOrderConfig fromCB(String? cb) {
    if (cb == null) return DisplayedOrderConfig.unknown;
    return DisplayedOrderConfig.values.firstWhere((e) => e.value == cb,
        orElse: () => DisplayedOrderConfig.unknown);
  }
}
