import 'cart_provider.dart' show CartLine;

/// Checkout summary derived from cart lines plus selected shipping.
///
/// All monetary amounts are in Rupiah (MINOR unit). Price/amount values are
/// always revalidated server-side before payment; this client-side summary is
/// informational only and never authoritative.
class CheckoutSummary {
  const CheckoutSummary._({required this.lines, required this.shippingFee});

  final List<CartLine> lines;
  final int shippingFee;

  /// Factory for building a summary from lines and shipping fee.
  factory CheckoutSummary.fromLines({
    required List<CartLine> lines,
    required int shippingFee,
  }) => CheckoutSummary._(
    lines: List.unmodifiable(lines),
    shippingFee: shippingFee,
  );

  int get subtotal => lines.fold(0, (sum, line) => sum + line.lineSubtotal);

  int get shipping => shippingFee;

  int get total => subtotal + shippingFee;

  bool get isEmpty => lines.isEmpty;
}
