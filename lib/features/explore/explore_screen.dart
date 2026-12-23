import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/adaptive_product_grid.dart';
import '../../core/widgets/state_views.dart';
import '../home/home_screen.dart';

/// Search and browse surface (spec 04 §8.2–8.3).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final TextEditingController _searchController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(publishedProductsProvider);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: widget.initialQuery.isEmpty,
          decoration: const InputDecoration(
            hintText: 'Cari produk atau toko...',
            prefixIcon: Icon(Icons.search),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (value) {
            final query = value.trim();
            setState(() => _query = query);
            final next = query.isEmpty
                ? '/explore'
                : '/explore?q=${Uri.encodeComponent(query)}';
            GoRouter.of(context).go(next);
          },
          onChanged: (value) {
            if (value.isEmpty && _query.isNotEmpty) {
              setState(() => _query = '');
            }
          },
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              tooltip: 'Hapus pencarian',
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: products.when(
        data: (items) {
          final filtered = _query.isEmpty
              ? items
              : items
                    .where(
                      (p) =>
                          p.name.toLowerCase().contains(_query.toLowerCase()),
                    )
                    .toList();
          if (filtered.isEmpty) {
            return EmptyStateView(
              icon: Icons.search_off,
              title: _query.isEmpty ? 'Belum ada produk' : 'Tidak ada hasil',
              message: _query.isEmpty
                  ? 'Produk yang dipublikasikan akan tampil di sini.'
                  : 'Coba kata kunci lain atau periksa ejaan.',
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= AppBreakpoints.compact) {
                return AdaptiveProductGrid(products: filtered);
              }
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: filtered.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) =>
                    _ProductListRow(product: filtered[index]),
              );
            },
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat produk...'),
        error: (error, _) => ErrorStateView(
          message: 'Gagal memuat produk.',
          onRetry: () => ref.invalidate(publishedProductsProvider),
        ),
      ),
    );
  }
}

class _ProductListRow extends ConsumerWidget {
  const _ProductListRow({required this.product});

  final dynamic product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variants = ref.watch(productVariantsProvider(product.id as String));
    return Card(
      child: InkWell(
        onTap: () => context.push('/product/${product.id}'),
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    variants.when(
                      data: (list) => list.isEmpty
                          ? const Text(
                              'Stok habis',
                              style: AppTypography.caption,
                            )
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
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
