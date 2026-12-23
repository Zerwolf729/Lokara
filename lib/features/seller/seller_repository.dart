import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/network/supabase_client.dart';

/// Seller-owned store summary.
class SellerStore {
  const SellerStore({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.slug,
    required this.storeStatus,
    required this.verificationStatus,
    this.description,
  });

  final String id;
  final String ownerId;
  final String name;
  final String slug;
  final String storeStatus;
  final String verificationStatus;
  final String? description;

  factory SellerStore.fromJson(Map<String, dynamic> json) => SellerStore(
    id: json['id'] as String,
    ownerId: json['owner_id'] as String,
    name: json['name'] as String,
    slug: json['slug'] as String,
    storeStatus: json['store_status'] as String? ?? 'draft',
    verificationStatus: json['verification_status'] as String? ?? 'pending',
    description: json['description'] as String?,
  );
}

/// Seller product summary.
class SellerProduct {
  const SellerProduct({
    required this.id,
    required this.storeId,
    required this.name,
    required this.slug,
    required this.productStatus,
    required this.moderationStatus,
    this.description,
  });

  final String id;
  final String storeId;
  final String name;
  final String slug;
  final String productStatus;
  final String moderationStatus;
  final String? description;

  factory SellerProduct.fromJson(Map<String, dynamic> json) => SellerProduct(
    id: json['id'] as String,
    storeId: json['store_id'] as String,
    name: json['name'] as String,
    slug: json['slug'] as String,
    productStatus: json['product_status'] as String? ?? 'draft',
    moderationStatus: json['moderation_status'] as String? ?? 'pending',
    description: json['description'] as String?,
  );
}

/// Seller repository. RLS restricts reads/writes to the seller's own store.
class SellerRepository {
  const SellerRepository._();

  static const SellerRepository _instance = SellerRepository._();
  factory SellerRepository() => _instance;

  SupabaseClient get _db => SupabaseBootstrap.client;

  String? get _userId => SupabaseBootstrap.client.auth.currentUser?.id;

  Future<SellerStore?> fetchOwnStore() async {
    final userId = _userId;
    if (userId == null) return null;
    final rows = await _db
        .from('stores')
        .select()
        .order('created_at', ascending: false)
        .limit(1);
    if (rows.isEmpty) return null;
    return SellerStore.fromJson(rows.first);
  }

  Future<List<SellerProduct>> fetchStoreProducts(String storeId) async {
    final rows = await _db
        .from('products')
        .select()
        .eq('store_id', storeId)
        .order('created_at', ascending: false);
    return rows.map((row) => SellerProduct.fromJson(row)).toList();
  }

  /// Creates a draft product with initial variant (no published state).
  Future<SellerProduct> createDraftProduct({
    required String storeId,
    required String name,
    required String slug,
    String? description,
  }) async {
    final row = await _db
        .from('products')
        .insert({
          'store_id': storeId,
          'name': name,
          'slug': slug,
          'description': description,
          'product_status': 'draft',
          'moderation_status': 'pending',
        })
        .select()
        .single();
    return SellerProduct.fromJson(row);
  }

  /// Updates the store profile fields the owner is allowed to change.
  /// Store status and verification status are not owner-writable.
  Future<void> updateStoreProfile({
    required String storeId,
    required String name,
    required String slug,
    String? description,
  }) async {
    await _db
        .from('stores')
        .update({'name': name, 'slug': slug, 'description': description})
        .eq('id', storeId);
  }

  /// Updates a seller-owned product (draft/inactive only via direct row;
  /// activation goes through publish_product for trusted validation).
  Future<SellerProduct> updateDraftProduct({
    required String productId,
    required String name,
    required String slug,
    String? description,
  }) async {
    final row = await _db
        .from('products')
        .update({'name': name, 'slug': slug, 'description': description})
        .eq('id', productId)
        .select()
        .single();
    return SellerProduct.fromJson(row);
  }

  /// Publishes a product through trusted logic (requires verified store,
  /// at least one active variant).
  Future<void> publishProduct(String productId) async {
    await _db.rpc('publish_product', params: {'p_product_id': productId});
  }

  /// Adjusts inventory balance through the trusted RPC (locked row,
  /// negative-stock guard, stock movement audit).
  Future<int> adjustInventory({
    required String variantId,
    required int quantityDelta,
    required String reason,
  }) async {
    final result = await _db.rpc(
      'adjust_inventory',
      params: {
        'p_variant': variantId,
        'p_quantity_delta': quantityDelta,
        'p_reason': reason,
      },
    );
    return (result as int?) ?? 0;
  }

  /// Admin-only store verification decision (spec I).
  Future<bool> verifyStore(
    String storeId,
    String decision, {
    String? reason,
  }) async {
    final result = await _db.rpc(
      'verify_store',
      params: {
        'p_store_id': storeId,
        'p_decision': decision,
        'p_reason': reason,
      },
    );
    return result as bool? ?? false;
  }

  /// Creates a draft store owned by the signed-in user.
  /// RLS only permits `store_status` in ('draft', 'pending_verification');
  /// verification remains admin-controlled.
  Future<SellerStore> createStore({
    required String name,
    required String slug,
    String? description,
  }) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('User must be signed in');
    }
    final row = await _db
        .from('stores')
        .insert({
          'owner_id': userId,
          'name': name,
          'slug': slug,
          'description': description,
          'store_status': 'draft',
          'verification_status': 'pending',
        })
        .select()
        .single();
    return SellerStore.fromJson(row);
  }
}

final sellerRepositoryProvider = Provider<SellerRepository>(
  (_) => SellerRepository(),
);

final sellerStoreProvider = FutureProvider.autoDispose<SellerStore?>((
  ref,
) async {
  return ref.watch(sellerRepositoryProvider).fetchOwnStore();
});

final sellerProductsProvider = FutureProvider.autoDispose
    .family<List<SellerProduct>, String>((ref, storeId) async {
      return ref.watch(sellerRepositoryProvider).fetchStoreProducts(storeId);
    });
