import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/state_views.dart';
import 'orders_repository.dart';
import 'review_form.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(buyerOrdersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              message: 'Pesanan yang Anda buat akan muncul di sini.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(buyerOrdersProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ListTile(
                    title: Text(
                      order.orderNumber,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${_statusLabel(order.orderStatus)} - '
                      '${formatIdr(order.totalAmount)}\n'
                      '${order.storeName ?? 'Toko'} • '
                      '${order.createdAt.toLocal().toString().substring(0, 16)}',
                    ),
                    isThreeLine: true,
                    trailing: _orderActions(context, ref, order),
                    onTap: () => _showOrderDetail(context, ref, order),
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
  }

  /// Buyer-eligible actions for an order (spec 04 §8.10).
  /// Cancellation uses the trusted RPC; the client never updates order rows
  /// directly.
  Widget _orderActions(BuildContext context, WidgetRef ref, OrderModel order) {
    final canCancel =
        order.orderStatus == 'pending_payment' ||
        order.orderStatus == 'processing';
    if (!canCancel) return const Icon(Icons.chevron_right);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () async {
            try {
              await ref
                  .read(ordersRepositoryProvider)
                  .simulateCancellation(order.id);
              ref.invalidate(buyerOrdersProvider);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pesanan dibatalkan')),
              );
            } catch (error) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal membatalkan pesanan: $error')),
              );
            }
          },
          child: const Text('Batalkan'),
        ),
        const Icon(Icons.chevron_right),
      ],
    );
  }

  Future<void> _showOrderDetail(
    BuildContext context,
    WidgetRef ref,
    OrderModel order,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => _OrderDetailSheet(orderId: order.id, order: order),
    );
  }
}

String _statusLabel(String status) => status.replaceAll('_', ' ').toUpperCase();

class _OrderDetailSheet extends ConsumerStatefulWidget {
  const _OrderDetailSheet({required this.order, required this.orderId});

  final OrderModel order;
  final String orderId;

  @override
  ConsumerState<_OrderDetailSheet> createState() => _OrderDetailSheetState();
}

class _OrderDetailSheetState extends ConsumerState<_OrderDetailSheet> {
  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(orderItemsProvider(widget.orderId));
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return itemsAsync.when(
          data: (items) => ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(
                'Detail ${widget.order.orderNumber}',
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final item in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.productNameSnapshot),
                  subtitle: Text(
                    '${item.variantNameSnapshot} x ${item.quantity}',
                  ),
                  trailing: Text(formatIdr(item.lineTotal)),
                ),
              const Divider(height: AppSpacing.lg),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: Text(
                  formatIdr(widget.order.totalAmount),
                  style: AppTypography.title.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.order.orderStatus == 'delivered') ...[
                const Text('Berikan ulasan', style: AppTypography.label),
                const SizedBox(height: AppSpacing.xs),
                for (final item in items)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: ReviewForm(
                        orderItemId: item.id,
                        productName: item.productNameSnapshot,
                        onSubmitted: (reviewId) {
                          ref.invalidate(orderItemsProvider(widget.orderId));
                        },
                      ),
                    ),
                  ),
              ] else
                const Text(
                  'Ulasan hanya tersedia untuk pesanan yang telah diterima.',
                  style: AppTypography.caption,
                ),
            ],
          ),
          loading: () => const LoadingStateView(label: 'Memuat detail...'),
          error: (error, _) =>
              ErrorStateView(message: 'Gagal memuat detail: $error'),
        );
      },
    );
  }
}
