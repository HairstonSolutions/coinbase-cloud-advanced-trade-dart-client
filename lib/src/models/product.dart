import 'package:coinbase_cloud_advanced_trade_client/src/models/products/equity_product_details.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/services/tools.dart';
import 'package:decimal/decimal.dart';

/// A representation of a product.
class Product {
  /// The product ID.
  final String? productId;

  /// The price of the product.
  final Decimal? price;

  /// The percentage change in price over the last 24 hours.
  final Decimal? pricePercentageChange24h;

  /// The volume over the last 24 hours.
  final Decimal? volume24h;

  /// The percentage change in volume over the last 24 hours.
  final Decimal? volumePercentageChange24h;

  /// The base increment.
  final Decimal? baseIncrement;

  /// The quote increment.
  final Decimal? quoteIncrement;

  /// The minimum quote size.
  final Decimal? quoteMinSize;

  /// The maximum quote size.
  final Decimal? quoteMaxSize;

  /// The minimum base size.
  final Decimal? baseMinSize;

  /// The maximum base size.
  final Decimal? baseMaxSize;

  /// The base name.
  final String? baseName;

  /// The quote name.
  final String? quoteName;

  /// Whether the product is watched.
  final bool? watched;

  /// Whether the product is disabled.
  final bool? isDisabled;

  /// Whether the product is new.
  final bool? isNew;

  /// The status of the product.
  final String? status;

  /// Whether the product is cancel-only.
  final bool? cancelOnly;

  /// Whether the product is limit-only.
  final bool? limitOnly;

  /// Whether the product is post-only.
  final bool? postOnly;

  /// Whether trading is disabled for the product.
  final bool? tradingDisabled;

  /// Whether the product is in auction mode.
  final bool? auctionMode;

  /// The type of the product.
  final String? productType;

  /// The quote currency ID.
  final String? quoteCurrencyId;

  /// The base currency ID.
  final String? baseCurrencyId;

  /// The FCM trading session details.
  final Map<String, dynamic>? fcmTradingSessionDetails;

  /// The mid-market price.
  final Decimal? midMarketPrice;

  /// The alias for the product.
  final String? alias;

  /// The aliases for the product.
  final List<String>? aliasTo;

  /// The base display symbol.
  final String? baseDisplaySymbol;

  /// The quote display symbol.
  final String? quoteDisplaySymbol;

  /// Whether the product is view-only.
  final bool? viewOnly;

  /// The price increment.
  final Decimal? priceIncrement;

  /// The display name.
  final String? displayName;

  /// The product venue.
  final String? productVenue;

  /// The approximate quote volume over the last 24 hours.
  final Decimal? approximateQuote24hVolume;

  /// The time the product was created.
  final DateTime? newAt;

  /// The market cap.
  final Decimal? marketCap;

  /// The color associated with the product's icon.
  final String? iconColor;

  /// The URL of the product's icon.
  final String? iconUrl;

  /// A display name that overrides [displayName], when set.
  final String? displayNameOverwrite;

  /// A description of the product.
  final String? aboutDescription;

  /// The best bid price.
  final Decimal? bestBidPrice;

  /// The best ask price.
  final Decimal? bestAskPrice;

  /// The highest price over the last 24 hours.
  final Decimal? high24h;

  /// The lowest price over the last 24 hours.
  final Decimal? low24h;

  /// The future product details.
  final Map<String, dynamic>? futureProductDetails;

  /// The prediction market product details.
  final Map<String, dynamic>? predictionMarketProductDetails;

  /// The equity product details, when this product is an equity.
  final EquityProductDetails? equityProductDetails;

  /// Product constructor
  Product({
    this.productId,
    this.price,
    this.pricePercentageChange24h,
    this.volume24h,
    this.volumePercentageChange24h,
    this.baseIncrement,
    this.quoteIncrement,
    this.quoteMinSize,
    this.quoteMaxSize,
    this.baseMinSize,
    this.baseMaxSize,
    this.baseName,
    this.quoteName,
    this.watched,
    this.isDisabled,
    this.isNew,
    this.status,
    this.cancelOnly,
    this.limitOnly,
    this.postOnly,
    this.tradingDisabled,
    this.auctionMode,
    this.productType,
    this.quoteCurrencyId,
    this.baseCurrencyId,
    this.fcmTradingSessionDetails,
    this.midMarketPrice,
    this.alias,
    this.aliasTo,
    this.baseDisplaySymbol,
    this.quoteDisplaySymbol,
    this.viewOnly,
    this.priceIncrement,
    this.displayName,
    this.productVenue,
    this.approximateQuote24hVolume,
    this.newAt,
    this.marketCap,
    this.iconColor,
    this.iconUrl,
    this.displayNameOverwrite,
    this.aboutDescription,
    this.bestBidPrice,
    this.bestAskPrice,
    this.high24h,
    this.low24h,
    this.futureProductDetails,
    this.predictionMarketProductDetails,
    this.equityProductDetails,
  });

  /// Creates a Product from a Coinbase JSON object.
  Product.fromCBJson(Map<String, dynamic> json)
      : productId = json['product_id'],
        price = nullableDecimal(json, 'price'),
        pricePercentageChange24h =
            nullableDecimal(json, 'price_percentage_change_24h'),
        volume24h = nullableDecimal(json, 'volume_24h'),
        volumePercentageChange24h =
            nullableDecimal(json, 'volume_percentage_change_24h'),
        baseIncrement = nullableDecimal(json, 'base_increment'),
        quoteIncrement = nullableDecimal(json, 'quote_increment'),
        quoteMinSize = nullableDecimal(json, 'quote_min_size'),
        quoteMaxSize = nullableDecimal(json, 'quote_max_size'),
        baseMinSize = nullableDecimal(json, 'base_min_size'),
        baseMaxSize = nullableDecimal(json, 'base_max_size'),
        baseName = json['base_name'],
        quoteName = json['quote_name'],
        watched = json['watched'],
        isDisabled = json['is_disabled'],
        isNew = json['new'],
        status = json['status'],
        cancelOnly = json['cancel_only'],
        limitOnly = json['limit_only'],
        postOnly = json['post_only'],
        tradingDisabled = json['trading_disabled'],
        auctionMode = json['auction_mode'],
        productType = json['product_type'],
        quoteCurrencyId = json['quote_currency_id'],
        baseCurrencyId = json['base_currency_id'],
        fcmTradingSessionDetails = json['fcm_trading_session_details'],
        midMarketPrice = nullableDecimal(json, 'mid_market_price'),
        alias = json['alias'],
        aliasTo = List<String>.from(json['alias_to'] ?? []),
        baseDisplaySymbol = json['base_display_symbol'],
        quoteDisplaySymbol = json['quote_display_symbol'],
        viewOnly = json['view_only'],
        priceIncrement = nullableDecimal(json, 'price_increment'),
        displayName = json['display_name'],
        productVenue = json['product_venue'],
        approximateQuote24hVolume =
            nullableDecimal(json, 'approximate_quote_24h_volume'),
        newAt = DateTime.tryParse(json['new_at'] ?? ''),
        marketCap = nullableDecimal(json, 'market_cap'),
        iconColor = json['icon_color'],
        iconUrl = json['icon_url'],
        displayNameOverwrite = json['display_name_overwrite'],
        aboutDescription = json['about_description'],
        bestBidPrice = nullableDecimal(json, 'best_bid_price'),
        bestAskPrice = nullableDecimal(json, 'best_ask_price'),
        high24h = nullableDecimal(json, 'high_24h'),
        low24h = nullableDecimal(json, 'low_24h'),
        futureProductDetails = json['future_product_details'],
        predictionMarketProductDetails =
            json['prediction_market_product_details'],
        equityProductDetails = json['equity_product_details'] != null
            ? EquityProductDetails.fromCBJson(
                json['equity_product_details'] as Map<String, dynamic>)
            : null;

  /// Creates a Product from a JSON object.
  Product.fromJson(Map<String, dynamic> json)
      : productId = json['productId'],
        price = nullableDecimal(json, 'price'),
        pricePercentageChange24h =
            nullableDecimal(json, 'pricePercentageChange24h'),
        volume24h = nullableDecimal(json, 'volume24h'),
        volumePercentageChange24h =
            nullableDecimal(json, 'volumePercentageChange24h'),
        baseIncrement = nullableDecimal(json, 'baseIncrement'),
        quoteIncrement = nullableDecimal(json, 'quoteIncrement'),
        quoteMinSize = nullableDecimal(json, 'quoteMinSize'),
        quoteMaxSize = nullableDecimal(json, 'quoteMaxSize'),
        baseMinSize = nullableDecimal(json, 'baseMinSize'),
        baseMaxSize = nullableDecimal(json, 'baseMaxSize'),
        baseName = json['baseName'],
        quoteName = json['quoteName'],
        watched = json['watched'],
        isDisabled = json['isDisabled'],
        isNew = json['isNew'],
        status = json['status'],
        cancelOnly = json['cancelOnly'],
        limitOnly = json['limitOnly'],
        postOnly = json['postOnly'],
        tradingDisabled = json['tradingDisabled'],
        auctionMode = json['auctionMode'],
        productType = json['productType'],
        quoteCurrencyId = json['quoteCurrencyId'],
        baseCurrencyId = json['baseCurrencyId'],
        fcmTradingSessionDetails = json['fcmTradingSessionDetails'],
        midMarketPrice = nullableDecimal(json, 'midMarketPrice'),
        alias = json['alias'],
        aliasTo = List<String>.from(json['aliasTo'] ?? []),
        baseDisplaySymbol = json['baseDisplaySymbol'],
        quoteDisplaySymbol = json['quoteDisplaySymbol'],
        viewOnly = json['viewOnly'],
        priceIncrement = nullableDecimal(json, 'priceIncrement'),
        displayName = json['displayName'],
        productVenue = json['productVenue'],
        approximateQuote24hVolume =
            nullableDecimal(json, 'approximateQuote24hVolume'),
        newAt = DateTime.tryParse(json['newAt'] ?? ''),
        marketCap = nullableDecimal(json, 'marketCap'),
        iconColor = json['iconColor'],
        iconUrl = json['iconUrl'],
        displayNameOverwrite = json['displayNameOverwrite'],
        aboutDescription = json['aboutDescription'],
        bestBidPrice = nullableDecimal(json, 'bestBidPrice'),
        bestAskPrice = nullableDecimal(json, 'bestAskPrice'),
        high24h = nullableDecimal(json, 'high24h'),
        low24h = nullableDecimal(json, 'low24h'),
        futureProductDetails = json['futureProductDetails'],
        predictionMarketProductDetails = json['predictionMarketProductDetails'],
        equityProductDetails = json['equityProductDetails'] != null
            ? EquityProductDetails.fromJson(
                json['equityProductDetails'] as Map<String, dynamic>)
            : null;

  /// Converts a Product to a JSON object.
  Map<String, dynamic> toJson() => {
        'productId': productId,
        'price': price?.toString(),
        'pricePercentageChange24h': pricePercentageChange24h?.toString(),
        'volume24h': volume24h?.toString(),
        'volumePercentageChange24h': volumePercentageChange24h?.toString(),
        'baseIncrement': baseIncrement?.toString(),
        'quoteIncrement': quoteIncrement?.toString(),
        'quoteMinSize': quoteMinSize?.toString(),
        'quoteMaxSize': quoteMaxSize?.toString(),
        'baseMinSize': baseMinSize?.toString(),
        'baseMaxSize': baseMaxSize?.toString(),
        'baseName': baseName,
        'quoteName': quoteName,
        'watched': watched,
        'isDisabled': isDisabled,
        'isNew': isNew,
        'status': status,
        'cancelOnly': cancelOnly,
        'limitOnly': limitOnly,
        'postOnly': postOnly,
        'tradingDisabled': tradingDisabled,
        'auctionMode': auctionMode,
        'productType': productType,
        'quoteCurrencyId': quoteCurrencyId,
        'baseCurrencyId': baseCurrencyId,
        'fcmTradingSessionDetails': fcmTradingSessionDetails,
        'midMarketPrice': midMarketPrice?.toString(),
        'alias': alias,
        'aliasTo': aliasTo,
        'baseDisplaySymbol': baseDisplaySymbol,
        'quoteDisplaySymbol': quoteDisplaySymbol,
        'viewOnly': viewOnly,
        'priceIncrement': priceIncrement?.toString(),
        'displayName': displayName,
        'productVenue': productVenue,
        'approximateQuote24hVolume': approximateQuote24hVolume?.toString(),
        'newAt': newAt?.toIso8601String(),
        'marketCap': marketCap?.toString(),
        'iconColor': iconColor,
        'iconUrl': iconUrl,
        'displayNameOverwrite': displayNameOverwrite,
        'aboutDescription': aboutDescription,
        'bestBidPrice': bestBidPrice?.toString(),
        'bestAskPrice': bestAskPrice?.toString(),
        'high24h': high24h?.toString(),
        'low24h': low24h?.toString(),
        'futureProductDetails': futureProductDetails,
        'predictionMarketProductDetails': predictionMarketProductDetails,
        'equityProductDetails': equityProductDetails?.toJson(),
      };

  @override
  String toString() {
    return '{'
        'productId: $productId, '
        'price: $price, '
        'pricePercentageChange24h: $pricePercentageChange24h, '
        'volume24h: $volume24h, '
        'volumePercentageChange24h: $volumePercentageChange24h, '
        'baseIncrement: $baseIncrement, '
        'quoteIncrement: $quoteIncrement, '
        'quoteMinSize: $quoteMinSize, '
        'quoteMaxSize: $quoteMaxSize, '
        'baseMinSize: $baseMinSize, '
        'baseMaxSize: $baseMaxSize, '
        'baseName: $baseName, '
        'quoteName: $quoteName, '
        'watched: $watched, '
        'isDisabled: $isDisabled, '
        'isNew: $isNew, '
        'status: $status, '
        'cancelOnly: $cancelOnly, '
        'limitOnly: $limitOnly, '
        'postOnly: $postOnly, '
        'tradingDisabled: $tradingDisabled, '
        'auctionMode: $auctionMode, '
        'productType: $productType, '
        'quoteCurrencyId: $quoteCurrencyId, '
        'baseCurrencyId: $baseCurrencyId, '
        'fcmTradingSessionDetails: $fcmTradingSessionDetails, '
        'midMarketPrice: $midMarketPrice, '
        'alias: $alias, '
        'aliasTo: $aliasTo, '
        'baseDisplaySymbol: $baseDisplaySymbol, '
        'quoteDisplaySymbol: $quoteDisplaySymbol, '
        'viewOnly: $viewOnly, '
        'priceIncrement: $priceIncrement, '
        'displayName: $displayName, '
        'productVenue: $productVenue, '
        'approximateQuote24hVolume: $approximateQuote24hVolume, '
        'newAt: $newAt, '
        'marketCap: $marketCap, '
        'iconColor: $iconColor, '
        'iconUrl: $iconUrl, '
        'displayNameOverwrite: $displayNameOverwrite, '
        'aboutDescription: $aboutDescription, '
        'bestBidPrice: $bestBidPrice, '
        'bestAskPrice: $bestAskPrice, '
        'high24h: $high24h, '
        'low24h: $low24h, '
        'futureProductDetails: $futureProductDetails, '
        'predictionMarketProductDetails: $predictionMarketProductDetails, '
        'equityProductDetails: $equityProductDetails'
        '}';
  }
}
