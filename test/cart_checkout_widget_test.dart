import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lokara/features/cart/cart_provider.dart';
import 'package:lokara/features/cart/cart_repository.dart';
import 'package:lokara/features/cart/cart_screen.dart';
import 'package:lokara/features/cart/checkout_screen.dart';

Widget _harness({
  required Widget child,
  required AsyncValue<ActiveCart> cart,
  required String storeId,
  CartRepository? repository,
}) {
  final overrides = <Override>[
    activeCartProvider(storeId).overrideWith((ref) => Future.value(cart.value)),
  ];
  return ProviderScope(
    overrides: repository == null
        ? overrides
        : [...overrides, cartRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(home: child),
  );
}

void main() {
  group('CartScreen', () {
    testWidgets('shows cart lines with subtotal and checkout button', (
      tester,
    ) async {
      final cart = ActiveCart(
        storeId: 'store-1',
        lines: const [
          CartLine(
            itemId: 'i1',
            variantId: 'v1',
            variantName: 'Varian A',
            unitPrice: 10000,
            quantity: 2,
          ),
        ],
        items: const [],
      );

      await tester.pumpWidget(
        _harness(
          child: const CartScreen(storeId: 'store-1'),
          cart: AsyncValue.data(cart),
          storeId: 'store-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Varian A'), findsOneWidget);
      expect(find.text('Lanjut Checkout'), findsOneWidget);
      expect(find.textContaining('20.000'), findsOneWidget);
    });

    testWidgets('shows empty state when cart has no lines', (tester) async {
      await tester.pumpWidget(
        _harness(
          child: const CartScreen(storeId: 'store-1'),
          cart: AsyncValue.data(ActiveCart.empty('store-1')),
          storeId: 'store-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Keranjang kosong'), findsOneWidget);
      expect(find.text('Lanjut Checkout'), findsNothing);
    });
  });

  group('CheckoutScreen', () {
    testWidgets('shows empty state when no items to checkout', (tester) async {
      await tester.pumpWidget(
        _harness(
          child: const CheckoutScreen(storeId: 'store-1'),
          cart: AsyncValue.data(ActiveCart.empty('store-1')),
          storeId: 'store-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada item untuk di-checkout.'), findsOneWidget);
      expect(find.text('Konfirmasi Pesanan'), findsNothing);
    });

    testWidgets('renders totals from cart lines and confirm button', (
      tester,
    ) async {
      final cart = ActiveCart(
        storeId: 'store-1',
        lines: const [
          CartLine(
            itemId: 'i1',
            variantId: 'v1',
            variantName: 'Varian A',
            unitPrice: 10000,
            quantity: 3,
          ),
        ],
        items: const [],
      );

      await tester.pumpWidget(
        _harness(
          child: const CheckoutScreen(storeId: 'store-1'),
          cart: AsyncValue.data(cart),
          storeId: 'store-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Varian A x 3'), findsOneWidget);
      expect(find.text('Rp 30.000'), findsAtLeastNWidgets(1));
      expect(find.text('Konfirmasi Pesanan'), findsOneWidget);
    });
  });
}
