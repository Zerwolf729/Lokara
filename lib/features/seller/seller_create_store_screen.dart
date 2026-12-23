import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'seller_repository.dart';

/// Screen to create a draft store for the authenticated seller.
class SellerCreateStoreScreen extends ConsumerStatefulWidget {
  const SellerCreateStoreScreen({super.key});

  @override
  ConsumerState<SellerCreateStoreScreen> createState() =>
      _SellerCreateStoreScreenState();
}

class _SellerCreateStoreScreenState
    extends ConsumerState<SellerCreateStoreScreen> {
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

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final slug = _slugController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty || slug.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan slug toko wajib diisi.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await ref
          .read(sellerRepositoryProvider)
          .createStore(
            name: name,
            slug: slug,
            description: description.isEmpty ? null : description,
          );
      ref.invalidate(sellerStoreProvider);
      if (!mounted) return;
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal membuat toko: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Toko Baru')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text(
            'Daftarkan toko Anda di Lokara. Toko baru dimulai sebagai draft '
            'dan memerlukan verifikasi admin sebelum produk dapat tampil di publik.',
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.lg),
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
              labelText: 'Deskripsi Toko',
              border: OutlineInputBorder(),
            ),
            enabled: !_loading,
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Daftarkan Toko'),
          ),
        ],
      ),
    );
  }
}
