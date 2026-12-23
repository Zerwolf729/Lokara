import 'package:flutter_test/flutter_test.dart';
import 'package:lokara/features/cart/cart_repository.dart';

void main() {
  group('CartRepository tests', () {
    test('CartModel parses correctly', () {
      final json = {
        'id': 'cart-1',
        'user_id': 'user-1',
        'store_id': 'store-1',
        'cart_status': 'active',
      };
      final cart = Cart.fromJson(json);
      expect(cart.id, 'cart-1');
      expect(cart.storeId, 'store-1');
      expect(cart.status, 'active');
    });

    test('CartItemModel parses correctly', () {
      final json = {
        'id': 'item-1',
        'cart_id': 'cart-1',
        'variant_id': 'var-1',
        'quantity': 2,
      };
      final item = CartItem.fromJson(json);
      expect(item.id, 'item-1');
      expect(item.variantId, 'var-1');
      expect(item.quantity, 2);
    });
  });
}
