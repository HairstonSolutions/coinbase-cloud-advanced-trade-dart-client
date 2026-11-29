/// Trading capability and permission flags for an equity product.
class EquityTradingFlags {
  /// Whether the equity product is tradable.
  final bool? tradable;

  /// Whether the equity product is searchable.
  final bool? searchable;

  /// Whether buying is enabled.
  final bool? buyEnabled;

  /// Whether buying whole shares is enabled.
  final bool? buyWholeShares;

  /// Whether buying fractional shares is enabled.
  final bool? buyFractionalShares;

  /// Whether buying by notional value is enabled.
  final bool? buyNotional;

  /// Whether selling is enabled.
  final bool? sellEnabled;

  /// Whether selling whole shares is enabled.
  final bool? sellWholeShares;

  /// Whether selling fractional shares is enabled.
  final bool? sellFractionalShares;

  /// Whether selling by notional value is enabled.
  final bool? sellNotional;

  /// Creates an [EquityTradingFlags] instance.
  EquityTradingFlags({
    this.tradable,
    this.searchable,
    this.buyEnabled,
    this.buyWholeShares,
    this.buyFractionalShares,
    this.buyNotional,
    this.sellEnabled,
    this.sellWholeShares,
    this.sellFractionalShares,
    this.sellNotional,
  });

  /// Creates an [EquityTradingFlags] from a Coinbase JSON object.
  EquityTradingFlags.fromCBJson(Map<String, dynamic> json)
      : tradable = json['tradable'],
        searchable = json['searchable'],
        buyEnabled = json['buy_enabled'],
        buyWholeShares = json['buy_whole_shares'],
        buyFractionalShares = json['buy_fractional_shares'],
        buyNotional = json['buy_notional'],
        sellEnabled = json['sell_enabled'],
        sellWholeShares = json['sell_whole_shares'],
        sellFractionalShares = json['sell_fractional_shares'],
        sellNotional = json['sell_notional'];

  /// Creates an [EquityTradingFlags] from a JSON object.
  EquityTradingFlags.fromJson(Map<String, dynamic> json)
      : tradable = json['tradable'],
        searchable = json['searchable'],
        buyEnabled = json['buyEnabled'],
        buyWholeShares = json['buyWholeShares'],
        buyFractionalShares = json['buyFractionalShares'],
        buyNotional = json['buyNotional'],
        sellEnabled = json['sellEnabled'],
        sellWholeShares = json['sellWholeShares'],
        sellFractionalShares = json['sellFractionalShares'],
        sellNotional = json['sellNotional'];

  /// Converts an [EquityTradingFlags] to a JSON object.
  Map<String, dynamic> toJson() => {
        'tradable': tradable,
        'searchable': searchable,
        'buyEnabled': buyEnabled,
        'buyWholeShares': buyWholeShares,
        'buyFractionalShares': buyFractionalShares,
        'buyNotional': buyNotional,
        'sellEnabled': sellEnabled,
        'sellWholeShares': sellWholeShares,
        'sellFractionalShares': sellFractionalShares,
        'sellNotional': sellNotional,
      };

  @override
  String toString() {
    return '{'
        'tradable=$tradable, '
        'searchable=$searchable, '
        'buyEnabled=$buyEnabled, '
        'buyWholeShares=$buyWholeShares, '
        'buyFractionalShares=$buyFractionalShares, '
        'buyNotional=$buyNotional, '
        'sellEnabled=$sellEnabled, '
        'sellWholeShares=$sellWholeShares, '
        'sellFractionalShares=$sellFractionalShares, '
        'sellNotional=$sellNotional'
        '}';
  }
}
