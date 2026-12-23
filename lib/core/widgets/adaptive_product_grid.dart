import 'package:flutter/material.dart';

import '../../features/home/home_screen.dart' show ProductCard;
import '../models/product.dart';
import '../theme/app_spacing.dart';

/// Adaptive product grid (spec 04 §6.3–6.4).
///
/// Column count follows the centralized breakpoints:
/// - compact (<600): 2 columns
/// - medium (600–839): 3 columns
/// - expanded (>=840): 4 columns
///
/// Uses `LayoutBuilder` because the available width matters more than the
/// overall device width (spec 04 §6.2).
class AdaptiveProductGrid extends StatelessWidget {
  const AdaptiveProductGrid({
    super.key,
    required this.products,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
  });

  final List<Product> products;
  final EdgeInsets padding;
  final void Function(Product product)? onTap;

  static int columnsFor(double width) {
    if (width < AppBreakpoints.compact) return 2;
    if (width < AppBreakpoints.medium) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(constraints.maxWidth);
        return GridView.builder(
          padding: padding,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 0.72,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              onTap: onTap == null ? null : () => onTap!(product),
            );
          },
        );
      },
    );
  }
}
