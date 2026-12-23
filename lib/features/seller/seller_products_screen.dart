import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/state_views.dart';
import 'seller_repository.dart';

/// Seller Products screen (spec 04 §9.4): list own products with
/// publication/moderation state, plus draft product creation.
class SellerProductsScreen extends ConsumerWidget {
  const SellerProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(sellerStoreProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Produk Saya')),
      body: storeAsync.when(
        data: (store) {
          if (store == null) {
            return const EmptyStateView(
              icon: Icons.storefront_outlined,
              title: 'Belum ada toko',
              message: 'Buat toko untuk menambahkan produk.',
            );
          }
          final productsAsync = ref.watch(sellerProductsProvider(store.id));
          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(sellerProductsProvider(store.id)),
            child: productsAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return ListView(
                    children: [
                      const SizedBox(height: 120),
                      const EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: 'Belum ada produk',
                        message: 'Tambahkan produk pertama toko Anda. Produk baru dimulai sebagai draft dan perlu moderasi.',
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: ElevatedButton.icon(
                          onPressed: () => _createDraft(context, ref, store.id),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Produk Draft'),
                        ),
                      ),
                    ],
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: products.length + 1,
                  itemBuilder: (context, index) {
                    if (index == products.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: ElevatedButton.icon(
                          onPressed: () => _createDraft(context, ref, store.id),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Produk Draft'),
                        ),
                      );
                    }
                    final product = products[index];
                    final isPublished = product.productStatus == 'active';
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        title: Text(product.name),
                        subtitle: Text(
                          'Status: ${_statusLabel(product.productStatus)} • '
                          'Moderasi: ${_statusLabel(product.moderationStatus)}',
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isPublished ? Icons.visibility : Icons.publish,
                          ),
                          tooltip: isPublished
                              ? 'Diterbitkan'
                              : 'Terbitkan Produk',
                          onPressed: isPublished
                              ? null
                              : () async {
                                  try {
                                    await ref
                                        .read(sellerRepositoryProvider)
                                        .publishProduct(product.id);
                                    ref.invalidate(
                                      sellerProductsProvider(store.id),
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Produk diterbitkan'),
                                      ),
                                    );
                                  } catch (error) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Gagal menerbitkan: $error',
                                        ),
                                      ),
                                    );
                                  }
                                },
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const LoadingStateView(label: 'Memuat produk...'),
              error: (error, _) =>
                  ErrorStateView(message: 'Gagal memuat produk: $error'),
            ),
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat toko...'),
        error: (error, _) =>
            ErrorStateView(message: 'Gagal memuat toko: $error'),
      ),
    );
  }

  Future<void> _createDraft(
    BuildContext context,
    WidgetRef ref,
    String storeId,
  ) async {
    final nameController = TextEditingController();
    final slugController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Produk Draft Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama produk'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: slugController,
              decoration: const InputDecoration(
                labelText: 'Slug',
                hintText: 'nama-produk',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Simpan Draft'),
          ),
        ],
      ),
    );

    final name = nameController.text.trim();
    final slug = slugController.text.trim();
    nameController.dispose();
    slugController.dispose();

    if (submitted != true || name.isEmpty || slug.isEmpty) return;

    try {
      await ref
          .read(sellerRepositoryProvider)
          .createDraftProduct(storeId: storeId, name: name, slug: slug);
      ref.invalidate(sellerProductsProvider(storeId));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Draft produk dibuat')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuat produk: $error')));
    }
  }
}

String _statusLabel(String value) => value.replaceAll('_', ' ');
