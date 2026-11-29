/// The futures underlying type.
enum FuturesUnderlyingType {
  /// Unknown type.
  unknown('UNKNOWN_FUTURES_UNDERLYING_TYPE'),

  /// Spot.
  spot('FUTURES_UNDERLYING_TYPE_SPOT'),

  /// Index. Named `indexType` because `index` is reserved on Dart enums.
  indexType('FUTURES_UNDERLYING_TYPE_INDEX'),

  /// Equity.
  equity('FUTURES_UNDERLYING_TYPE_EQUITY'),

  /// Equity Index.
  equityIndex('FUTURES_UNDERLYING_TYPE_EQUITY_INDEX'),

  /// Equity ETF.
  equityEtf('FUTURES_UNDERLYING_TYPE_EQUITY_ETF'),

  /// Pre IPO.
  preIpo('FUTURES_UNDERLYING_TYPE_PREIPO'),

  /// Commodity.
  commodity('FUTURES_UNDERLYING_TYPE_COMMOD'),

  /// Commodity ETF.
  commodityEtf('FUTURES_UNDERLYING_TYPE_COMMOD_ETF'),

  /// Commodity Index.
  commodityIndex('FUTURES_UNDERLYING_TYPE_COMMOD_INDEX'),

  /// ADR.
  adr('FUTURES_UNDERLYING_TYPE_ADR'),

  /// Foreign Equity.
  foreignEquity('FUTURES_UNDERLYING_TYPE_FOREIGN_EQUITY'),

  /// OTC.
  otc('FUTURES_UNDERLYING_TYPE_OTC');

  const FuturesUnderlyingType(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts a FuturesUnderlyingType to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates a FuturesUnderlyingType from a Coinbase string.
  ///
  /// Returns [FuturesUnderlyingType.unknown] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static FuturesUnderlyingType fromCB(String? cb) {
    if (cb == null) return FuturesUnderlyingType.unknown;
    return FuturesUnderlyingType.values.firstWhere((e) => e.value == cb,
        orElse: () => FuturesUnderlyingType.unknown);
  }
}
