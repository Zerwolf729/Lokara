import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'orders_repository.dart';

/// Review submission form (spec 04 §8.12).
///
/// Rating and body are validated client-side for UX; the trusted
/// `create_review` RPC enforces delivered-order eligibility and the
/// one-review-per-buyer/product rule. The UI never implies the review is
/// published before the backend confirms it.
class ReviewForm extends ConsumerStatefulWidget {
  const ReviewForm({
    super.key,
    required this.orderItemId,
    required this.productName,
    this.onSubmitted,
  });

  final String orderItemId;
  final String productName;
  final ValueChanged<String>? onSubmitted;

  @override
  ConsumerState<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<ReviewForm> {
  int _rating = 0;
  final _bodyController = TextEditingController();
  bool _submitting = false;
  String? _error;
  String? _confirmedReviewId;

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating < 1) {
      setState(() => _error = 'Pilih rating bintang terlebih dahulu.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final reviewId = await ref
          .read(ordersRepositoryProvider)
          .createReview(
            orderItemId: widget.orderItemId,
            rating: _rating,
            body: _bodyController.text.trim().isEmpty
                ? null
                : _bodyController.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _confirmedReviewId = reviewId;
      });
      widget.onSubmitted?.call(reviewId);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Gagal mengirim ulasan: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_confirmedReviewId != null) {
      return Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.secondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Ulasan tersimpan dan menunggu persetujuan admin.',
              style: AppTypography.body,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.productName, style: AppTypography.body),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                icon: Icon(
                  star <= _rating ? Icons.star : Icons.star_border,
                  color: AppColors.accent,
                ),
                tooltip: '$star bintang',
                onPressed: _submitting
                    ? null
                    : () => setState(() => _rating = star),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
          ],
        ),
        TextField(
          controller: _bodyController,
          maxLines: 3,
          maxLength: 2000,
          enabled: !_submitting,
          decoration: const InputDecoration(
            labelText: 'Ulasan (opsional)',
            border: OutlineInputBorder(),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              _error!,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Kirim Ulasan'),
        ),
      ],
    );
  }
}
