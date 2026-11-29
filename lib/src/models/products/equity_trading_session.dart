/// The trading session of an equity product.
enum EquityTradingSession {
  /// An unknown equity trading session.
  unknown('UNKNOWN_EQUITY_TRADING_SESSION'),

  /// Normal (regular market hours) trading session.
  normal('EQUITY_TRADING_SESSION_NORMAL'),

  /// After-hours trading session.
  afterHours('EQUITY_TRADING_SESSION_AFTER_HOURS'),

  /// Multi-session trading window.
  multiSession('EQUITY_TRADING_SESSION_MULTI_SESSION'),

  /// Overnight trading session.
  overnight('EQUITY_TRADING_SESSION_OVERNIGHT'),

  /// Pre-market trading session.
  preMarket('EQUITY_TRADING_SESSION_PRE_MARKET');

  const EquityTradingSession(this.value);

  /// The String value of the enum.
  final String value;

  /// Converts an [EquityTradingSession] to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates an [EquityTradingSession] from a Coinbase string.
  ///
  /// Returns [EquityTradingSession.unknown] when [cb] is null or
  /// unrecognised, so a payload that omits the field does not throw.
  static EquityTradingSession fromCB(String? cb) {
    if (cb == null) return EquityTradingSession.unknown;
    return EquityTradingSession.values.firstWhere((e) => e.value == cb,
        orElse: () => EquityTradingSession.unknown);
  }
}
