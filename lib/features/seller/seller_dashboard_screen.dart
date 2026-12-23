import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/state_views.dart';
import 'seller_repository.dart';

/// Seller Dashboard (spec 04 §9.2). Operational summaries only;
/// no fabricated sales or revenue metrics.
class SellerDashboardScreen extends ConsumerWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(sellerStoreProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Seller'),
        actions: [
          IconButton(
            tooltip: 'Mode Pembeli',
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => context.go('/'),
          ),
        ],
      ),
      body: storeAsync.when(
        data: (store) {
          if (store == null) {
            return EmptyStateView(
              icon: Icons.storefront_outlined,
              title: 'Belum punya toko',
              message: 'Buat toko untuk mulai berjualan di Lokara. Pendaftaran toko butuh verifikasi admin sebelum produk dapat tampil.',
              action: ElevatedButton(
                onPressed: () => context.push('/seller/store/create'),
                child: const Text('Buat Toko'),
              ),
            );
          }

          final isSellable =
              store.storeStatus == 'active' &&
              store.verificationStatus == 'verified';

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(sellerStoreProvider),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.store, color: AppColors.primary),
                    title: Text(store.name, style: AppTypography.title),
                    subtitle: Text(
                      'Status toko: ${_statusLabel(store.storeStatus)} • '
                      'Verifikasi: ${_statusLabel(store.verificationStatus)}',
                    ),
                  ),
                ),
                if (!isSellable)
                  Card(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.accent),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Produk tidak dapat tampil sampai toko aktif dan terverifikasi.',
                              style: AppTypography.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                _ActionTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'Produk',
                  subtitle: 'Kelola produk dan varian',
                  onTap: () => context.push('/seller/products'),
                ),
                _ActionTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'Pesanan Masuk',
                  subtitle: 'Pesanan toko Anda',
                  onTap: () => context.push('/seller/orders'),
                ),
                _ActionTile(
                  icon: Icons.store_mall_directory_outlined,
                  title: 'Pengaturan Toko',
                  subtitle: 'Profil, alamat, dan jam operasional',
                  onTap: () => context.push('/seller/store'),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Metrik penjualan akan tersedia setelah data transaksi terkumpul. '
                  'Lokara tidak menampilkan angka yang belum terverifikasi.',
                  style: AppTypography.caption,
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat toko...'),
        error: (error, _) =>
            ErrorStateView(message: 'Gagal memuat toko: $error'),
      ),
    );
  }
}

String _statusLabel(String value) => value.replaceAll('_', ' ');

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
