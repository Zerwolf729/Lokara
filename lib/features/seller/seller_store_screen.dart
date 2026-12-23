import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/state_views.dart';
import 'seller_repository.dart';

class SellerStoreScreen extends ConsumerStatefulWidget {
  const SellerStoreScreen({super.key});

  @override
  ConsumerState<SellerStoreScreen> createState() => _SellerStoreScreenState();
}

class _SellerStoreScreenState extends ConsumerState<SellerStoreScreen> {
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveStore(SellerStore store) async {
    setState(() => _loading = true);
    try {
      await ref
          .read(sellerRepositoryProvider)
          .updateStoreProfile(
            storeId: store.id,
            name: _nameController.text.trim(),
            slug: _slugController.text.trim(),
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
          );
      ref.invalidate(sellerStoreProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profil toko disimpan')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan profil toko: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeAsync = ref.watch(sellerStoreProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Toko')),
      body: storeAsync.when(
        data: (store) {
          if (store == null) {
            return const EmptyStateView(
              icon: Icons.storefront_outlined,
              title: 'Belum ada toko',
              message: 'Buat toko untuk mengelola profil bisnis Anda.',
            );
          }
          if (_nameController.text.isEmpty) {
            _nameController.text = store.name;
            _slugController.text = store.slug;
            _descriptionController.text = store.description ?? '';
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status Toko', style: AppTypography.label),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${_statusLabel(store.storeStatus)} • '
                        'Verifikasi: ${_statusLabel(store.verificationStatus)}',
                        style: AppTypography.body,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Toko',
                  border: OutlineInputBorder(),
                ),
                enabled: !_loading,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _slugController,
                decoration: const InputDecoration(
                  labelText: 'Slug (URL)',
                  border: OutlineInputBorder(),
                  hintText: 'nama-toko',
                ),
                enabled: !_loading,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                enabled: !_loading,
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: _loading ? null : () => _saveStore(store),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan Profil'),
              ),
            ],
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat profil...'),
        error: (error, _) =>
            ErrorStateView(message: 'Gagal memuat toko: $error'),
      ),
    );
  }

  String _statusLabel(String value) => value.replaceAll('_', ' ');
}
