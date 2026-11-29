import 'dart:convert';

import 'package:coinbase_cloud_advanced_trade_client/src/models/product.dart';
import 'package:logging/logging.dart';
import 'package:decimal/decimal.dart';
import 'package:test/test.dart';

import '../test_helpers.dart';
import '../tools.dart';

void main() {
  final Logger logger = setupLogger('product_test');

  group('Test Product Object Injection', () {
    String exampleProductJsonFile = 'models/examples/product.json';
    String? exampleProductCBJson;

    setUp(() async {
      exampleProductCBJson = await getJsonFromFile(exampleProductJsonFile);
    });

    test('Test Example Product JSON Import Object conversion', () {
      var cbJsonAsMap = jsonDecode(exampleProductCBJson!);
      Product? exampleProduct = Product.fromCBJson(cbJsonAsMap);

      logger.info('Product Object: $exampleProduct');

      expect(exampleProduct.productId, 'BTC-USD');
      expect(exampleProduct.price, Decimal.parse('43423.01'));
      expect(exampleProduct.pricePercentageChange24h, Decimal.parse('0.45'));
      expect(exampleProduct.volume24h, Decimal.parse('12345.67'));
      expect(exampleProduct.volumePercentageChange24h, Decimal.parse('2.34'));
      expect(exampleProduct.baseIncrement, Decimal.parse('0.00000001'));
      expect(exampleProduct.quoteIncrement, Decimal.parse('0.01'));
      expect(exampleProduct.quoteMinSize, Decimal.parse('1.00'));
      expect(exampleProduct.quoteMaxSize, Decimal.parse('1000000.00'));
      expect(exampleProduct.baseMinSize, Decimal.parse('0.0001'));
      expect(exampleProduct.baseMaxSize, Decimal.parse('200'));
      expect(exampleProduct.baseName, 'Bitcoin');
      expect(exampleProduct.quoteName, 'US Dollar');
      expect(exampleProduct.watched, false);
      expect(exampleProduct.isDisabled, false);
      expect(exampleProduct.isNew, false);
      expect(exampleProduct.status, 'online');
      expect(exampleProduct.cancelOnly, false);
      expect(exampleProduct.limitOnly, false);
      expect(exampleProduct.postOnly, false);
      expect(exampleProduct.tradingDisabled, false);
      expect(exampleProduct.auctionMode, false);
      expect(exampleProduct.productType, 'SPOT');
      expect(exampleProduct.quoteCurrencyId, 'USD');
      expect(exampleProduct.baseCurrencyId, 'BTC');
      expect(exampleProduct.midMarketPrice, Decimal.parse('43423.00'));
      expect(exampleProduct.alias, '');
      expect(exampleProduct.aliasTo, []);
      expect(exampleProduct.baseDisplaySymbol, 'BTC');
      expect(exampleProduct.quoteDisplaySymbol, 'USD');
      expect(exampleProduct.viewOnly, false);
      expect(exampleProduct.priceIncrement, Decimal.parse('0.01'));
      expect(exampleProduct.displayName, 'BTC/USD');
      expect(exampleProduct.productVenue, 'CBE');
      expect(
          exampleProduct.approximateQuote24hVolume, Decimal.parse('536000000'));
      expect(exampleProduct.newAt, DateTime.parse('2023-01-01T00:00:00Z'));
      expect(exampleProduct.marketCap, Decimal.parse('850000000000'));
      expect(exampleProduct.iconColor, '#F7931A');
      expect(exampleProduct.iconUrl, 'https://example.com/icons/btc.png');
      expect(exampleProduct.displayNameOverwrite, 'Bitcoin');
      expect(exampleProduct.aboutDescription,
          'Bitcoin is a decentralized digital currency.');
      expect(exampleProduct.bestBidPrice, Decimal.parse('43423.00'));
      expect(exampleProduct.bestAskPrice, Decimal.parse('43423.02'));
      expect(exampleProduct.high24h, Decimal.parse('44000.50'));
      expect(exampleProduct.low24h, Decimal.parse('42800.10'));
      expect(exampleProduct.equityProductDetails, isNull);
    });

    test('Example Product JSON Import, Serialize, deserialize', () {
      var cbJsonAsMap = jsonDecode(exampleProductCBJson!);
      Product exampleProduct = Product.fromCBJson(cbJsonAsMap);
      var serializedProduct = exampleProduct.toJson();

      Product deserializedProduct = Product.fromJson(serializedProduct);

      logger.info('Deserialized Product Object: $deserializedProduct');

      expect(deserializedProduct.productId, 'BTC-USD');
      expect(deserializedProduct.price, Decimal.parse('43423.01'));
      expect(
          deserializedProduct.pricePercentageChange24h, Decimal.parse('0.45'));
      expect(deserializedProduct.volume24h, Decimal.parse('12345.67'));
      expect(
          deserializedProduct.volumePercentageChange24h, Decimal.parse('2.34'));
      expect(deserializedProduct.baseIncrement, Decimal.parse('0.00000001'));
      expect(deserializedProduct.quoteIncrement, Decimal.parse('0.01'));
      expect(deserializedProduct.quoteMinSize, Decimal.parse('1.00'));
      expect(deserializedProduct.quoteMaxSize, Decimal.parse('1000000.00'));
      expect(deserializedProduct.baseMinSize, Decimal.parse('0.0001'));
      expect(deserializedProduct.baseMaxSize, Decimal.parse('200'));
      expect(deserializedProduct.baseName, 'Bitcoin');
      expect(deserializedProduct.quoteName, 'US Dollar');
      expect(deserializedProduct.watched, false);
      expect(deserializedProduct.isDisabled, false);
      expect(deserializedProduct.isNew, false);
      expect(deserializedProduct.status, 'online');
      expect(deserializedProduct.cancelOnly, false);
      expect(deserializedProduct.limitOnly, false);
      expect(deserializedProduct.postOnly, false);
      expect(deserializedProduct.tradingDisabled, false);
      expect(deserializedProduct.auctionMode, false);
      expect(deserializedProduct.productType, 'SPOT');
      expect(deserializedProduct.quoteCurrencyId, 'USD');
      expect(deserializedProduct.baseCurrencyId, 'BTC');
      expect(deserializedProduct.midMarketPrice, Decimal.parse('43423.00'));
      expect(deserializedProduct.alias, '');
      expect(deserializedProduct.aliasTo, []);
      expect(deserializedProduct.baseDisplaySymbol, 'BTC');
      expect(deserializedProduct.quoteDisplaySymbol, 'USD');
      expect(deserializedProduct.viewOnly, false);
      expect(deserializedProduct.priceIncrement, Decimal.parse('0.01'));
      expect(deserializedProduct.displayName, 'BTC/USD');
      expect(deserializedProduct.productVenue, 'CBE');
      expect(deserializedProduct.approximateQuote24hVolume,
          Decimal.parse('536000000'));
      expect(deserializedProduct.newAt, DateTime.parse('2023-01-01T00:00:00Z'));
      expect(deserializedProduct.marketCap, Decimal.parse('850000000000'));
      expect(deserializedProduct.iconColor, '#F7931A');
      expect(deserializedProduct.iconUrl, 'https://example.com/icons/btc.png');
      expect(deserializedProduct.displayNameOverwrite, 'Bitcoin');
      expect(deserializedProduct.aboutDescription,
          'Bitcoin is a decentralized digital currency.');
      expect(deserializedProduct.bestBidPrice, Decimal.parse('43423.00'));
      expect(deserializedProduct.bestAskPrice, Decimal.parse('43423.02'));
      expect(deserializedProduct.high24h, Decimal.parse('44000.50'));
      expect(deserializedProduct.low24h, Decimal.parse('42800.10'));
      expect(deserializedProduct.equityProductDetails, isNull);

      logger.info('Serialized Product: ${jsonEncode(deserializedProduct)}');
    });

    test('Product without the optional display and price fields parses', () {
      Product product = Product.fromCBJson({'product_id': 'BTC-USD'});

      expect(product.iconColor, isNull);
      expect(product.iconUrl, isNull);
      expect(product.displayNameOverwrite, isNull);
      expect(product.aboutDescription, isNull);
      expect(product.bestBidPrice, isNull);
      expect(product.bestAskPrice, isNull);
      expect(product.high24h, isNull);
      expect(product.low24h, isNull);
      expect(product.equityProductDetails, isNull);
    });
  });
}
