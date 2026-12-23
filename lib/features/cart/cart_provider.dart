import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency.dart';
import 'cart_repository.dart';

/// Cart line for the active cart of a single store.
class CartLine {
  const CartLine({
    required this.itemId,
    required this.variantId,
    required this.variantName,
    required this.unitPrice,
    required this.quantity,
  });

  final String? itemId;
  final String variantId;
  final String variantName;
  final int unitPrice;
  final int quantity;

  int get lineSubtotal => unitPrice * quantity;

  factory CartLine.fromVariantRow(Map<String, dynamic> variant, int quantity) =>
      CartLine(
        itemId: null,
        variantId: variant['id'] as String,
        variantName: variant['variant_name'] as String,
        unitPrice: variant['price_amount'] as int,
        quantity: quantity,
      );
}

/// Aggregates active cart items with variant price snapshots.
///
/// Reads are client-side informational; authoritative totals come from the
/// trusted `create_order_from_cart` backend call before payment.
class ActiveCart {
  const ActiveCart({
    required this.storeId,
    required this.lines,
    required this.items,
  });

  final String storeId;
  final List<CartLine> lines;
  final List<Map<String, dynamic>> items;

  bool get isEmpty => lines.isEmpty;

  int get subtotal => lines.fold(0, (sum, line) => sum + line.lineSubtotal);

  factory ActiveCart.empty(String storeId) =>
      ActiveCart(storeId: storeId, lines: const [], items: const []);
}

/// Active cart provider keyed by store id (MVP: one cart per store).
final activeCartProvider = FutureProvider.autoDispose
    .family<ActiveCart, String>((ref, storeId) async {
      final repo = ref.watch(cartRepositoryProvider);
      final rows = await repo.fetchCartItemsWithVariants(storeId: storeId);
      if (rows.isEmpty) return ActiveCart.empty(storeId);

      final lines = <CartLine>[];
      for (final row in rows) {
        final item = row['item'] as CartItem;
        final variant = row['variant'] as Map<String, dynamic>?;
        if (variant == null) continue;
        lines.add(CartLine.fromVariantRow(variant, item.quantity));
      }

      return ActiveCart(storeId: storeId, lines: lines, items: rows);
    });

/// Format helper reused by cart and checkout screens.
String formatPrice(int amount) => formatIdr(amount);
