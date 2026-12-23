import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/state_views.dart';
import 'cart_provider.dart';
import 'cart_repository.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key, required this.storeId});

  final String storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(activeCartProvider(storeId));

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: cartAsync.when(
        data: (cart) {
          if (cart.isEmpty) {
            return const EmptyStateView(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang kosong',
              message: 'Belum ada produk dalam keranjang toko ini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: cart.lines.length,
            separatorBuilder: (_, __) => const Divider(height: AppSpacing.lg),
            itemBuilder: (context, index) {
              final line = cart.lines[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.variantName,
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatPrice(line.unitPrice),
                          style: AppTypography.label.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: line.quantity > 1
                                  ? () async {
                                      await ref
                                          .read(cartRepositoryProvider)
                                          .setItemQuantity(
                                            storeId: storeId,
                                            variantId: line.variantId,
                                            quantity: line.quantity - 1,
                                          );
                                      ref.invalidate(
                                        activeCartProvider(storeId),
                                      );
                                    }
                                  : null,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Text(
                                '${line.quantity}',
                                style: AppTypography.body,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                await ref
                                    .read(cartRepositoryProvider)
                                    .setItemQuantity(
                                      storeId: storeId,
                                      variantId: line.variantId,
                                      quantity: line.quantity + 1,
                                    );
                                ref.invalidate(activeCartProvider(storeId));
                              },
                            ),
                            const Spacer(),
                            IconButton(
                              color: AppColors.error,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                await ref
                                    .read(cartRepositoryProvider)
                                    .removeItem(
                                      storeId: storeId,
                                      variantId: line.variantId,
                                    );
                                ref.invalidate(activeCartProvider(storeId));
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat keranjang...'),
        error: (err, _) =>
            ErrorStateView(message: 'Gagal memuat keranjang: $err'),
      ),
      bottomNavigationBar: cartAsync.maybeWhen(
        data: (cart) {
          if (cart.isEmpty) return const SizedBox.shrink();
          return Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Subtotal', style: AppTypography.caption),
                    Text(
                      formatPrice(cart.subtotal),
                      style: AppTypography.title.copyWith(
                        color: AppColors.primary,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => context.push('/checkout/$storeId'),
                  child: const Text('Lanjut Checkout'),
                ),
              ],
            ),
          );
        },
        orElse: () => const SizedBox.shrink(),
      ),
    );
  }
}
