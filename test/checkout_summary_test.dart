import 'package:flutter_test/flutter_test.dart';
import 'package:lokara/features/cart/cart_provider.dart';
import 'package:lokara/features/cart/checkout_summary.dart';

void main() {
  group('CheckoutSummary', () {
    test('totals items and shipping into total', () {
      final summary = CheckoutSummary.fromLines(
        lines: const [
          CartLine(
            itemId: 'i1',
            variantId: 'v1',
            variantName: 'A',
            unitPrice: 10000,
            quantity: 2,
          ),
          CartLine(
            itemId: 'i2',
            variantId: 'v2',
            variantName: 'B',
            unitPrice: 5000,
            quantity: 1,
          ),
        ],
        shippingFee: 12000,
      );

      expect(summary.subtotal, 25000);
      expect(summary.shipping, 12000);
      expect(summary.total, 37000);
    });

    test('empty lines produce zero subtotal', () {
      final summary = CheckoutSummary.fromLines(
        lines: const [],
        shippingFee: 0,
      );

      expect(summary.subtotal, 0);
      expect(summary.total, 0);
      expect(summary.isEmpty, isTrue);
    });

    test('non-empty lines are not empty', () {
      final summary = CheckoutSummary.fromLines(
        lines: const [
          CartLine(
            itemId: 'i1',
            variantId: 'v1',
            variantName: 'A',
            unitPrice: 1,
            quantity: 1,
          ),
        ],
        shippingFee: 0,
      );

      expect(summary.isEmpty, isFalse);
      expect(summary.total, 1);
    });
  });
}
