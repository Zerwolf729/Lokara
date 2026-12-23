import 'package:flutter_test/flutter_test.dart';
import 'package:lokara/features/orders/orders_repository.dart';

void main() {
  group('OrderModel', () {
    test('parses order JSON', () {
      final order = OrderModel.fromJson({
        'id': 'o1',
        'order_number': 'LR20261218abcd',
        'buyer_id': 'b1',
        'store_id': 's1',
        'order_status': 'pending_payment',
        'currency': 'IDR',
        'total_amount': 37000,
        'created_at': '2026-12-18T10:00:00Z',
        'buyer_note': 'tolong cepat',
      });

      expect(order.orderNumber, 'LR20261218abcd');
      expect(order.orderStatus, 'pending_payment');
      expect(order.totalAmount, 37000);
      expect(order.buyerNote, 'tolong cepat');
    });
  });

  group('OrderItemModel', () {
    test('parses order item JSON', () {
      final item = OrderItemModel.fromJson({
        'id': 'oi1',
        'order_id': 'o1',
        'product_name_snapshot': 'Kopi Lokal',
        'variant_name_snapshot': '250g',
        'unit_price_amount': 15000,
        'quantity': 2,
        'line_total': 30000,
      });

      expect(item.productNameSnapshot, 'Kopi Lokal');
      expect(item.variantNameSnapshot, '250g');
      expect(item.unitPriceAmount, 15000);
      expect(item.quantity, 2);
      expect(item.lineTotal, 30000);
    });
  });

  group('OrderModel', () {
    test('parses store name from embedded stores select', () {
      final order = OrderModel.fromJson({
        'id': 'o2',
        'order_number': 'LR20261218efgh',
        'buyer_id': 'b1',
        'store_id': 's1',
        'order_status': 'processing',
        'currency': 'IDR',
        'total_amount': 50000,
        'created_at': '2026-12-18T10:00:00Z',
        'stores': {'name': 'Toko Kopi'},
      });

      expect(order.storeName, 'Toko Kopi');
    });

    test('parses store name from flat store_name field', () {
      final order = OrderModel.fromJson({
        'id': 'o3',
        'order_number': 'LR20261218ijkl',
        'buyer_id': 'b1',
        'store_id': 's2',
        'order_status': 'delivered',
        'currency': 'IDR',
        'total_amount': 75000,
        'created_at': '2026-12-18T12:00:00Z',
        'store_name': 'Toko Sejahtera',
      });

      expect(order.storeName, 'Toko Sejahtera');
      expect(order.orderStatus, 'delivered');
    });
  });
}
