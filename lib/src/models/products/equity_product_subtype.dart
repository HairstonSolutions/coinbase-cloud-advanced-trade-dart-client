/// The subtype classification of an equity product.
enum EquityProductSubtype {
  /// Unspecified equity product subtype.
  unspecified('EQUITY_PRODUCT_SUBTYPE_UNSPECIFIED'),

  /// Common stock.
  commonStock('EQUITY_PRODUCT_SUBTYPE_COMMON_STOCK'),

  /// Preferred stock.
  preferredStock('EQUITY_PRODUCT_SUBTYPE_PREFERRED_STOCK'),

  /// Preferred American Depositary Receipt (ADR).
  preferredAdr('EQUITY_PRODUCT_SUBTYPE_PREFERRED_ADR'),

  /// Special stock.
  specialStock('EQUITY_PRODUCT_SUBTYPE_SPECIAL_STOCK'),

  /// Index. Named `indexType` because `index` is reserved on Dart enums.
  indexType('EQUITY_PRODUCT_SUBTYPE_INDEX'),

  /// Warrant.
  warrant('EQUITY_PRODUCT_SUBTYPE_WARRANT'),

  /// American Depositary Receipt (ADR).
  adr('EQUITY_PRODUCT_SUBTYPE_ADR'),

  /// Rights.
  rights('EQUITY_PRODUCT_SUBTYPE_RIGHTS'),

  /// Shares of beneficial interest.
  sharesOfBeneficialInterest(
      'EQUITY_PRODUCT_SUBTYPE_SHARES_OF_BENEFICIAL_INTEREST'),

  /// Certificates.
  certificates('EQUITY_PRODUCT_SUBTYPE_CERTIFICATES'),

  /// Units.
  units('EQUITY_PRODUCT_SUBTYPE_UNITS'),

  /// Debt issue.
  debtIssue('EQUITY_PRODUCT_SUBTYPE_DEBT_ISSUE'),

  /// Option.
  option('EQUITY_PRODUCT_SUBTYPE_OPTION'),

  /// Exchange-traded fund (ETF).
  etf('EQUITY_PRODUCT_SUBTYPE_ETF');

  const EquityProductSubtype(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts an [EquityProductSubtype] to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates an [EquityProductSubtype] from a Coinbase string.
  ///
  /// Returns [EquityProductSubtype.unspecified] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static EquityProductSubtype fromCB(String? cb) {
    if (cb == null) return EquityProductSubtype.unspecified;
    return EquityProductSubtype.values.firstWhere((e) => e.value == cb,
        orElse: () => EquityProductSubtype.unspecified);
  }
}
