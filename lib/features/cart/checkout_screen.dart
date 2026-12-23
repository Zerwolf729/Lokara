import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/state_views.dart';
import '../checkout/payment_repository.dart';
import 'cart_provider.dart';
import 'cart_repository.dart';
import 'checkout_summary.dart';

/// Checkout screen (spec 04 §8.8): review items, choose address,
/// choose fulfillment, show totals, submit via trusted backend RPC.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.storeId});

  final String storeId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  List<Address> _addresses = const [];
  List<ShippingOption> _shipping = const [];
  String? _selectedAddressId;
  String? _selectedShippingId;
  bool _submitting = false;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCheckoutContext();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadCheckoutContext() async {
    final repo = ref.read(cartRepositoryProvider);
    try {
      final addresses = await repo.fetchAddresses();
      final options = await repo.fetchShippingOptions(widget.storeId);
      if (!mounted) return;
      setState(() {
        _addresses = addresses;
        _shipping = options;
        _selectedAddressId = addresses.firstOrNull?.id;
      });
    } catch (_) {
      // RLS errors surface through the order submission feedback below.
    }
  }

  int get _selectedShippingFee => _selectedShippingId == null
      ? 0
      : (_shipping
                .where((s) => s.id == _selectedShippingId)
                .firstOrNull
                ?.feeAmount ??
            0);

  Future<void> _placeOrder() async {
    final repo = ref.read(cartRepositoryProvider);
    final userId = repo.currentUserId;
    if (_selectedAddressId == null ||
        _selectedShippingId == null ||
        userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih alamat dan pengiriman, atau masuk untuk melanjutkan.',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final note = _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim();
      final result = await repo.createOrder(
        storeId: widget.storeId,
        idempotencyKey:
            '$userId:${widget.storeId}:${DateTime.now().millisecondsSinceEpoch}',
        addressId: _selectedAddressId!,
        shippingOptionId: _selectedShippingId!,
        buyerNote: note,
      );

      if (!mounted) return;
      setState(() => _submitting = false);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Pesanan dibuat'),
          content: Text(
            'Order ${result.orderId} menunggu pembayaran.\n\n'
            'Lanjutkan ke pembayaran Midtrans Snap Sandbox untuk menyelesaikan pesanan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Nanti'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                await _startPayment(result.orderId);
              },
              child: const Text('Bayar Sekarang'),
            ),
          ],
        ),
      );
      ref.invalidate(activeCartProvider(widget.storeId));
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuat pesanan: $error')));
    }
  }

  /// Starts payment through the trusted Edge Function. The gateway redirect is
  /// presented to the buyer; the client never marks the order as paid.
  Future<void> _startPayment(String orderId) async {
    try {
      final payment = await ref
          .read(paymentRepositoryProvider)
          .initiatePayment(orderId);
      if (!mounted) return;
      final redirectUrl = payment.redirectUrl;
      if (redirectUrl == null || redirectUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gateway pembayaran tidak mengembalikan URL redirect.',
            ),
          ),
        );
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pembayaran'),
          content: Text(
            'Transaksi ${payment.paymentReference} sudah disiapkan.\n\n'
            'Selesaikan pembayaran melalui gateway. Status pembayaran hanya '
            'dikonfirmasi dari server setelah webhook diterima.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memulai pembayaran: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(activeCartProvider(widget.storeId));

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cart.when(
        data: (active) {
          if (active.isEmpty) {
            return const EmptyStateView(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang kosong',
              message: 'Tidak ada item untuk di-checkout.',
            );
          }
          final summary = CheckoutSummary.fromLines(
            lines: active.lines,
            shippingFee: _selectedShippingFee,
          );
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Ringkasan Pesanan', style: AppTypography.headline),
              const SizedBox(height: AppSpacing.sm),
              for (final line in active.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${line.variantName} x ${line.quantity}',
                          style: AppTypography.body,
                        ),
                      ),
                      Text(
                        formatPrice(line.lineSubtotal),
                        style: AppTypography.body,
                      ),
                    ],
                  ),
                ),
              const Divider(height: AppSpacing.lg),
              _AddressSection(
                addresses: _addresses,
                selectedId: _selectedAddressId,
                onSelected: (id) => setState(() => _selectedAddressId = id),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ShippingSection(
                options: _shipping,
                selectedId: _selectedShippingId,
                onSelected: (id) => setState(() => _selectedShippingId = id),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan pesanan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Text('Subtotal'),
                  const Spacer(),
                  Text(
                    formatPrice(summary.subtotal),
                    style: AppTypography.body,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text('Biaya pengiriman'),
                  const Spacer(),
                  Text(
                    formatPrice(summary.shipping),
                    style: AppTypography.body,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Total', style: AppTypography.title),
                  const Spacer(),
                  Text(
                    formatPrice(summary.total),
                    style: AppTypography.title.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: _submitting ? null : _placeOrder,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Konfirmasi Pesanan'),
              ),
            ],
          );
        },
        loading: () => const LoadingStateView(label: 'Memuat checkout...'),
        error: (error, _) =>
            ErrorStateView(message: 'Gagal memuat data checkout: $error'),
      ),
    );
  }
}

class _AddressSection extends StatelessWidget {
  const _AddressSection({
    required this.addresses,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Address> addresses;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (addresses.isEmpty) {
      return const Text(
        'Belum ada alamat tersimpan.',
        style: AppTypography.caption,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Alamat Pengiriman', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        RadioGroup<String>(
          groupValue: selectedId,
          onChanged: onSelected,
          child: Column(
            children: [
              for (final address in addresses)
                RadioListTile(
                  value: address.id,
                  title: Text(address.label),
                  subtitle: Text(
                    '${address.recipientName} - ${address.city}, ${address.province}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShippingSection extends StatelessWidget {
  const _ShippingSection({
    required this.options,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ShippingOption> options;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const Text(
        'Belum ada pilihan pengiriman aktif.',
        style: AppTypography.caption,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pilihan Pengiriman', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        RadioGroup<String>(
          groupValue: selectedId,
          onChanged: onSelected,
          child: Column(
            children: [
              for (final option in options)
                RadioListTile(
                  value: option.id,
                  title: Text(option.optionName),
                  subtitle: Text(
                    '${option.shippingMethod == 'store_pickup' ? 'Ambil di toko' : 'Antar'} - '
                    '${formatPrice(option.feeAmount)}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
