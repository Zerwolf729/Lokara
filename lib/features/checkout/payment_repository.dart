import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/network/supabase_client.dart';

/// Result of a payment initiation through the trusted Edge Function.
class PaymentInitiation {
  const PaymentInitiation({
    required this.paymentId,
    required this.paymentReference,
    this.snapToken,
    this.redirectUrl,
  });

  final String paymentId;
  final String paymentReference;
  final String? snapToken;
  final String? redirectUrl;

  factory PaymentInitiation.fromJson(Map<String, dynamic> json) =>
      PaymentInitiation(
        paymentId: json['paymentId'] as String,
        paymentReference: json['paymentReference'] as String,
        snapToken: json['snapToken'] as String?,
        redirectUrl: json['redirectUrl'] as String?,
      );
}

/// Payment repository. Edge Functions hold provider credentials; the client
/// never sees the Midtrans server key and never marks an order paid.
/// The client supplies a stable idempotency key so a retry after a network
/// failure cannot create a duplicate provider transaction.
class PaymentRepository {
  const PaymentRepository._();

  static const PaymentRepository _instance = PaymentRepository._();
  factory PaymentRepository() => _instance;

  SupabaseClient get _db => SupabaseBootstrap.client;

  /// Starts payment for an order through the `initiate-payment` Edge Function.
  /// The returned redirect URL must be presented by the gateway flow; a client
  /// redirect is never treated as proof of payment.
  /// [idempotencyKey] is derived from the order (caller should persist it for
  /// the duration of the checkout attempt) so retries reuse the same attempt.
  Future<PaymentInitiation> initiatePayment(
    String orderId, {
    String? idempotencyKey,
  }) async {
    final response = await _db.functions.invoke(
      'initiate-payment',
      body: {
        'orderId': orderId,
        if (idempotencyKey != null && idempotencyKey.isNotEmpty)
          'idempotencyKey': idempotencyKey,
      },
    );

    if (response.status != 200) {
      throw StateError(
        'Gagal memulai pembayaran (status ${response.status}): ${response.data}',
      );
    }

    return PaymentInitiation.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (_) => PaymentRepository(),
);
