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
import '../catalog/catalog_repository.dart';

final publishedProductsProvider = FutureProvider<List<Product>>((ref) async {
  return ref.watch(catalogRepositoryProvider).fetchPublishedProducts();
});

final productVariantsProvider =
    FutureProvider.family<List<ProductVariant>, String>((ref, productId) async {
      return ref
          .watch(catalogRepositoryProvider)
          .fetchVariantsForProduct(productId);
    });

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(publishedProductsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokara'),
        actions: [
          IconButton(
            tooltip: 'Pesanan',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/orders'),
          ),
          IconButton(
            tooltip: 'Akun',
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/account'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(publishedProductsProvider),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _HeroBanner(onSearchTap: () => context.push('/explore')),
            ),
            products.when(
              data: (items) => items.isEmpty
                  ? const SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: 'Belum ada produk',
                        message: 'Produk dari toko lokal di Balikpapan akan tampil di sini.',
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 0.72,
                            ),
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            ProductCard(product: items[index]),
                      ),
                    ),
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: LoadingStateView(label: 'Memuat produk...'),
              ),
              error: (error, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorStateView(
                  message: 'Gagal memuat produk. Periksa koneksi Anda.',
                  onRetry: () => ref.invalidate(publishedProductsProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brandGradientStart, AppColors.brandGradientEnd],
        ),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Belanja dari toko lokal\nBalikpapan & Kalimantan Timur',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: onSearchTap,
            borderRadius: BorderRadius.circular(AppRadii.control),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: Row(
                children: const [
                  Icon(Icons.search, color: AppColors.textSecondary),
                  SizedBox(width: 8),
                  Text(
                    'Cari produk atau toko...',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Product discovery card. Shows image placeholder, name, status, and price
/// loaded from eligible variants.
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;

  /// Optional tap override; defaults to navigating to the product detail.
  final void Function()? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variants = ref.watch(productVariantsProvider(product.id));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? () => context.push('/product/${product.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: AppColors.primaryLight,
                child: const Icon(
                  Icons.image_outlined,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  variants.when(
                    data: (list) => list.isEmpty
                        ? const Text('Stok habis', style: AppTypography.caption)
                        : Text(
                            formatIdr(
                              list
                                  .map((v) => v.priceAmount)
                                  .reduce((a, b) => a < b ? a : b),
                            ),
                            style: AppTypography.label.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                    loading: () =>
                        const Text('...', style: AppTypography.caption),
                    error: (_, __) => const Text(
                      'Harga tidak tersedia',
                      style: AppTypography.caption,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
