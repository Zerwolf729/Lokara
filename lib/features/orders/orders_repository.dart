import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/network/supabase_client.dart';

/// Order DTO representing a buyer or seller order record.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.buyerId,
    required this.storeId,
    required this.orderStatus,
    required this.currency,
    required this.totalAmount,
    required this.createdAt,
    this.storeName,
    this.buyerNote,
  });

  final String id;
  final String orderNumber;
  final String buyerId;
  final String storeId;
  final String orderStatus;
  final String currency;
  final int totalAmount;
  final DateTime createdAt;
  final String? storeName;
  final String? buyerNote;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final store = json['stores'];
    final storeName = store is Map<String, dynamic>
        ? store['name'] as String?
        : null;
    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String,
      buyerId: json['buyer_id'] as String,
      storeId: json['store_id'] as String,
      orderStatus: json['order_status'] as String,
      currency: json['currency'] as String? ?? 'IDR',
      totalAmount: (json['total_amount'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      storeName: storeName ?? json['store_name'] as String?,
      buyerNote: json['buyer_note'] as String?,
    );
  }
}

/// Order item DTO.
class OrderItemModel {
  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productNameSnapshot,
    required this.variantNameSnapshot,
    required this.unitPriceAmount,
    required this.quantity,
    required this.lineTotal,
  });

  final String id;
  final String orderId;
  final String productNameSnapshot;
  final String variantNameSnapshot;
  final int unitPriceAmount;
  final int quantity;
  final int lineTotal;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    id: json['id'] as String,
    orderId: json['order_id'] as String,
    productNameSnapshot: json['product_name_snapshot'] as String,
    variantNameSnapshot: json['variant_name_snapshot'] as String,
    unitPriceAmount: (json['unit_price_amount'] as num).toInt(),
    quantity: json['quantity'] as int,
    lineTotal: (json['line_total'] as num).toInt(),
  );
}

/// Orders repository. Enforces RLS via Supabase client.
class OrdersRepository {
  const OrdersRepository._();

  static const OrdersRepository _instance = OrdersRepository._();
  factory OrdersRepository() => _instance;

  SupabaseClient get _db => SupabaseBootstrap.client;

  Future<List<OrderModel>> fetchBuyerOrders() async {
    final rows = await _db
        .from('orders')
        .select('*, stores!inner(name)')
        .order('created_at', ascending: false);
    return rows.map((row) => OrderModel.fromJson(row)).toList();
  }

  Future<List<OrderItemModel>> fetchOrderItems(String orderId) async {
    final rows = await _db.from('order_items').select().eq('order_id', orderId);
    return rows.map((row) => OrderItemModel.fromJson(row)).toList();
  }

  /// Orders scoped to one store (seller view). RLS restricts rows to
  /// stores the authenticated user can manage.
  Future<List<OrderModel>> fetchStoreOrders(String storeId) async {
    final rows = await _db
        .from('orders')
        .select('*, stores!inner(name)')
        .eq('store_id', storeId)
        .order('created_at', ascending: false);
    return rows.map((row) => OrderModel.fromJson(row)).toList();
  }

  /// Buyer cancels an order (pre-shipment) via the trusted RPC.
  /// Throws on failure (order state, authorization, or ownership).
  Future<void> cancelOrder(String orderId, {String? reason}) async {
    await _db.rpc(
      'transition_order',
      params: {
        'p_order_id': orderId,
        'p_target_status': 'cancelled',
        'p_reason': reason,
      },
    );
  }

  /// Simulated cancellation via trusted RPC (records events + releases
  /// reservations). Buyer or admin.
  Future<bool> simulateCancellation(String orderId, {String? reason}) async {
    final result = await _db.rpc(
      'simulate_order_cancellation',
      params: {'p_order_id': orderId, 'p_reason': reason},
    );
    return result as bool? ?? false;
  }

  /// Seller advances fulfillment status via trusted RPC.
  /// Allowed targets: processing, ready_to_ship, shipped, delivered.
  Future<void> advanceFulfillment(
    String orderId,
    String targetStatus, {
    String? reason,
  }) async {
    await _db.rpc(
      'transition_order',
      params: {
        'p_order_id': orderId,
        'p_target_status': targetStatus,
        'p_reason': reason,
      },
    );
  }

  /// Writes a review for a delivered order item (one review per buyer/product).
  Future<String> createReview({
    required String orderItemId,
    required int rating,
    String? body,
  }) async {
    final result = await _db.rpc(
      'create_review',
      params: {
        'p_order_item_id': orderItemId,
        'p_rating': rating,
        'p_body': body,
      },
    );
    return result as String;
  }
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (_) => OrdersRepository(),
);

final buyerOrdersProvider = FutureProvider.autoDispose<List<OrderModel>>((
  ref,
) async {
  return ref.watch(ordersRepositoryProvider).fetchBuyerOrders();
});

final orderItemsProvider = FutureProvider.autoDispose
    .family<List<OrderItemModel>, String>((ref, orderId) async {
      return ref.watch(ordersRepositoryProvider).fetchOrderItems(orderId);
    });

final storeOrdersProvider = FutureProvider.autoDispose
    .family<List<OrderModel>, String>((ref, storeId) async {
      return ref.watch(ordersRepositoryProvider).fetchStoreOrders(storeId);
    });
