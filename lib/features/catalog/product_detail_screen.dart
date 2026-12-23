import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/product.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/state_views.dart';
import '../cart/cart_repository.dart';
import '../home/home_screen.dart';

/// Product Detail (spec 04 §8.4).
///
/// Compact: single scrolling column with a fixed bottom action bar.
/// Medium/expanded: two-column split (media left, details right) per §6.4.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  ProductVariant? _selectedVariant;
  int _quantity = 1;

  void _ensureSelection(List<ProductVariant> variants) {
    // Side effect only from event handlers or a post-frame callback, never
    // during build, so the action bar rebuilds with the chosen variant.
    if (_selectedVariant != null || variants.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedVariant != null) return;
      setState(() => _selectedVariant = variants.first);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(publishedProductsProvider);
    final variantsAsync = ref.watch(productVariantsProvider(widget.productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: productsAsync.when(
        data: (products) {
          final product = products
              .where((p) => p.id == widget.productId)
              .firstOrNull;
          if (product == null) {
            return const EmptyStateView(
              icon: Icons.error_outline,
              title: 'Produk tidak ditemukan',
              message: 'Produk mungkin sudah dihapus atau tidak aktif.',
            );
          }
          return variantsAsync.when(
            data: (variants) {
              _ensureSelection(variants);
              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= AppBreakpoints.medium;
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: _ProductMedia(product: product),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: _ProductDetails(
                              product: product,
                              variants: variants,
                              selected: _selectedVariant,
                              onSelect: (v) =>
                                  setState(() => _selectedVariant = v),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      _ProductMedia(product: product, height: 260),
                      const SizedBox(height: AppSpacing.md),
                      _ProductDetails(
                        product: product,
                        variants: variants,
                        selected: _selectedVariant,
                        onSelect: (v) => setState(() => _selectedVariant = v),
                        showMediaSpacing: false,
                      ),
                      const SizedBox(height: 96),
                    ],
                  );
                },
              );
            },
            loading: () => const LoadingStateView(label: 'Memuat varian...'),
            error: (_, __) =>
                const ErrorStateView(message: 'Gagal memuat varian.'),
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat produk...'),
        error: (_, __) => const ErrorStateView(message: 'Gagal memuat produk.'),
      ),
      bottomNavigationBar: variantsAsync.maybeWhen(
        data: (variants) {
          if (variants.isEmpty) return const SizedBox.shrink();
          final storeId = productsAsync.valueOrNull
              ?.where((p) => p.id == widget.productId)
              .firstOrNull
              ?.storeId;
          if (storeId == null) return const SizedBox.shrink();
          return _ActionBar(
            storeId: storeId,
            variant: _selectedVariant,
            quantity: _quantity,
            onQuantityChanged: (value) => setState(() => _quantity = value),
          );
        },
        orElse: () => const SizedBox.shrink(),
      ),
    );
  }
}

class _ProductMedia extends StatelessWidget {
  const _ProductMedia({required this.product, this.height});

  final Product product;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: height == null ? 4 / 3 : 1.6,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: const Center(
          child: Icon(Icons.image_outlined, size: 80, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({
    required this.product,
    required this.variants,
    required this.selected,
    required this.onSelect,
    this.showMediaSpacing = true,
  });

  final Product product;
  final List<ProductVariant> variants;
  final ProductVariant? selected;
  final ValueChanged<ProductVariant> onSelect;
  final bool showMediaSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.name, style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        if (product.storeName != null) ...[
          Text(
            product.storeName!,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(
          selected != null ? formatIdr(selected!.priceAmount) : 'Pilih varian',
          style: AppTypography.title.copyWith(
            color: AppColors.primary,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Varian Tersedia', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        if (variants.isEmpty)
          const Text(
            'Stok kosong / tidak ada varian aktif.',
            style: AppTypography.caption,
          )
        else
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: variants
                .map(
                  (v) => ChoiceChip(
                    label: Text(v.variantName),
                    selected: selected?.id == v.id,
                    onSelected: (_) => onSelect(v),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Deskripsi', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Text(
          product.description ?? 'Tidak ada deskripsi produk.',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({
    required this.storeId,
    required this.variant,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final String storeId;
  final ProductVariant? variant;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  Future<void> _addToCart(
    BuildContext context,
    WidgetRef ref, {
    required bool goToCheckout,
  }) async {
    final selected = variant;
    if (selected == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(cartRepositoryProvider)
          .setItemQuantity(
            storeId: storeId,
            variantId: selected.id,
            quantity: quantity,
          );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menambahkan ke keranjang: $error')),
      );
      return;
    }
    if (!context.mounted) return;
    if (goToCheckout) {
      context.push('/checkout/$storeId');
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ditambahkan ke keranjang.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = variant;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            _QuantityStepper(quantity: quantity, onChanged: onQuantityChanged),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: selected == null
                    ? null
                    : () => _addToCart(context, ref, goToCheckout: false),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('+ Keranjang'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ElevatedButton(
                onPressed: selected == null
                    ? null
                    : () => _addToCart(context, ref, goToCheckout: true),
                child: const Text('Beli Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove),
          tooltip: 'Kurangi jumlah',
          onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
        ),
        Text('$quantity', style: AppTypography.body),
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: 'Tambah jumlah',
          onPressed: () => onChanged(quantity + 1),
        ),
      ],
    );
  }
}
