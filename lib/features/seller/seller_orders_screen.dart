import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/state_views.dart';
import '../orders/orders_repository.dart';
import 'seller_repository.dart';

/// Seller orders list (spec 04 §9.6): orders for the seller's own store,
/// filtered by status via the order status label.
class SellerOrdersScreen extends ConsumerWidget {
  const SellerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(sellerStoreProvider);

    return storeAsync.when(
      data: (store) {
        if (store == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Pesanan Masuk')),
            body: const EmptyStateView(
              icon: Icons.storefront_outlined,
              title: 'Belum ada toko',
              message: 'Buat toko untuk menerima pesanan.',
            ),
          );
        }
        final ordersAsync = ref.watch(storeOrdersProvider(store.id));
        return Scaffold(
          appBar: AppBar(title: const Text('Pesanan Masuk')),
          body: ordersAsync.when(
            data: (orders) {
              if (orders.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada pesanan',
                  message: 'Pesanan dari pembeli akan muncul di sini.',
                );
              }
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(storeOrdersProvider(store.id)),
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final next = _nextStatus(order.orderStatus);
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        title: Text(order.orderNumber),
                        subtitle: Text(
                          '${_statusLabel(order.orderStatus)} - '
                          '${formatIdr(order.totalAmount)}',
                        ),
                        isThreeLine: true,
                        trailing: next == null
                            ? const Icon(Icons.chevron_right)
                            : TextButton(
                                onPressed: () async {
                                  try {
                                    await ref
                                        .read(ordersRepositoryProvider)
                                        .advanceFulfillment(order.id, next);
                                    ref.invalidate(
                                      storeOrdersProvider(store.id),
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Status pesanan diubah ke ${_statusLabel(next)}',
                                        ),
                                      ),
                                    );
                                  } catch (error) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Gagal mengubah status: $error',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Text(_statusLabel(next)),
                              ),
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const LoadingStateView(label: 'Memuat pesanan...'),
            error: (error, _) =>
                ErrorStateView(message: 'Gagal memuat pesanan: $error'),
          ),
        );
      },
      loading: () => const LoadingStateView(label: 'Memuat toko...'),
      error: (error, _) => ErrorStateView(message: 'Gagal memuat toko: $error'),
    );
  }
}

String _statusLabel(String status) => status.replaceAll('_', ' ').toUpperCase();

/// Next allowed seller fulfillment status (lifecycle per spec 03 §10.2 D).
String? _nextStatus(String current) {
  switch (current) {
    case 'pending_payment':
      return 'processing';
    case 'processing':
      return 'ready_to_ship';
    case 'ready_to_ship':
      return 'shipped';
    case 'shipped':
      return 'delivered';
    default:
      return null;
  }
}
