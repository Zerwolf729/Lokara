import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'auth_provider.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.session?.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun Saya')),
      body: user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_circle_outlined,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text('Belum Masuk', style: AppTypography.headline),
                    const SizedBox(height: 8),
                    const Text(
                      'Masuk untuk melihat pesanan, alamat, dan mengelola toko Anda.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton(
                      onPressed: () => context.push('/login'),
                      child: const Text('Masuk / Daftar'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.person, color: AppColors.primary),
                  ),
                  title: Text(
                    user.email ?? 'Pengguna Lokara',
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text('ID: ${user.id.substring(0, 8)}...'),
                ),
                const Divider(height: AppSpacing.lg),
                ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: const Text('Pesanan Saya'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/orders'),
                ),
                ListTile(
                  leading: const Icon(Icons.store),
                  title: const Text('Dashboard Seller'),
                  subtitle: const Text('Kelola toko dan produk'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/seller/dashboard'),
                ),
                const Divider(height: AppSpacing.lg),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text(
                    'Keluar',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () async {
                    await ref.read(authProvider.notifier).signOut();
                    if (!context.mounted) return;
                    context.go('/');
                  },
                ),
              ],
            ),
    );
  }
}
