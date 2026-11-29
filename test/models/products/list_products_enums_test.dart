import 'package:coinbase_cloud_advanced_trade_client/src/models/orders/product_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/contract_expiry_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/expiring_contract_status.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/futures_underlying_type.dart';
import 'package:coinbase_cloud_advanced_trade_client/src/models/products/products_sort_order.dart';
import 'package:test/test.dart';

void main() {
  group('List Products enums', () {
    test('ProductType round-trips every documented value', () {
      expect(ProductType.values.map((e) => e.toCB()), [
        'UNKNOWN_PRODUCT_TYPE',
        'SPOT',
        'FUTURE',
        'EQUITY',
        'OPTION_GROUP',
        'FUTURE_GROUP',
      ]);
      for (final e in ProductType.values) {
        expect(ProductType.fromCB(e.toCB()), e);
      }
      expect(ProductType.fromCB(null), ProductType.unknownProductType);
      expect(ProductType.fromCB('NOPE'), ProductType.unknownProductType);
    });

    test('ContractExpiryType round-trips every documented value', () {
      expect(ContractExpiryType.values.map((e) => e.toCB()),
          ['UNKNOWN_CONTRACT_EXPIRY_TYPE', 'EXPIRING', 'PERPETUAL']);
      for (final e in ContractExpiryType.values) {
        expect(ContractExpiryType.fromCB(e.toCB()), e);
      }
      expect(ContractExpiryType.fromCB(null), ContractExpiryType.unknown);
      expect(ContractExpiryType.fromCB('NOPE'), ContractExpiryType.unknown);
    });

    test('ExpiringContractStatus round-trips every documented value', () {
      expect(ExpiringContractStatus.values.map((e) => e.toCB()), [
        'UNKNOWN_EXPIRING_CONTRACT_STATUS',
        'STATUS_UNEXPIRED',
        'STATUS_EXPIRED',
        'STATUS_ALL',
      ]);
      for (final e in ExpiringContractStatus.values) {
        expect(ExpiringContractStatus.fromCB(e.toCB()), e);
      }
      expect(
          ExpiringContractStatus.fromCB(null), ExpiringContractStatus.unknown);
      expect(ExpiringContractStatus.fromCB('NOPE'),
          ExpiringContractStatus.unknown);
    });

    test('ProductsSortOrder round-trips every documented value', () {
      expect(ProductsSortOrder.values.map((e) => e.toCB()), [
        'PRODUCTS_SORT_ORDER_UNDEFINED',
        'PRODUCTS_SORT_ORDER_VOLUME_24H_DESCENDING',
        'PRODUCTS_SORT_ORDER_LIST_TIME_DESCENDING',
      ]);
      for (final e in ProductsSortOrder.values) {
        expect(ProductsSortOrder.fromCB(e.toCB()), e);
      }
      expect(ProductsSortOrder.fromCB(null), ProductsSortOrder.undefined);
      expect(ProductsSortOrder.fromCB('NOPE'), ProductsSortOrder.undefined);
    });

    test('FuturesUnderlyingType round-trips every documented value', () {
      expect(FuturesUnderlyingType.values.map((e) => e.toCB()), [
        'UNKNOWN_FUTURES_UNDERLYING_TYPE',
        'FUTURES_UNDERLYING_TYPE_SPOT',
        'FUTURES_UNDERLYING_TYPE_INDEX',
        'FUTURES_UNDERLYING_TYPE_EQUITY',
        'FUTURES_UNDERLYING_TYPE_EQUITY_INDEX',
        'FUTURES_UNDERLYING_TYPE_EQUITY_ETF',
        'FUTURES_UNDERLYING_TYPE_PREIPO',
        'FUTURES_UNDERLYING_TYPE_COMMOD',
        'FUTURES_UNDERLYING_TYPE_COMMOD_ETF',
        'FUTURES_UNDERLYING_TYPE_COMMOD_INDEX',
        'FUTURES_UNDERLYING_TYPE_ADR',
        'FUTURES_UNDERLYING_TYPE_FOREIGN_EQUITY',
        'FUTURES_UNDERLYING_TYPE_OTC',
      ]);
      for (final e in FuturesUnderlyingType.values) {
        expect(FuturesUnderlyingType.fromCB(e.toCB()), e);
      }
      expect(FuturesUnderlyingType.fromCB(null), FuturesUnderlyingType.unknown);
      expect(
          FuturesUnderlyingType.fromCB('NOPE'), FuturesUnderlyingType.unknown);
    });
  });
}
