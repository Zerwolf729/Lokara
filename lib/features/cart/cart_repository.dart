import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/network/supabase_client.dart';

/// Cart DTO (MVP: one active cart per user/store).
class Cart {
  const Cart({
    required this.id,
    required this.userId,
    required this.storeId,
    required this.status,
  });

  final String id;
  final String userId;
  final String storeId;
  final String status;

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    storeId: json['store_id'] as String,
    status: json['cart_status'] as String? ?? 'active',
  );
}

/// CartItem DTO. Quantity is informational; price is never authoritative.
class CartItem {
  const CartItem({
    required this.id,
    required this.cartId,
    required this.variantId,
    required this.quantity,
  });

  final String id;
  final String cartId;
  final String variantId;
  final int quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    id: json['id'] as String,
    cartId: json['cart_id'] as String,
    variantId: json['variant_id'] as String,
    quantity: json['quantity'] as int,
  );
}

/// Buyer address DTO.
class Address {
  const Address({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phoneNumber,
    required this.addressLine,
    required this.province,
    required this.city,
    this.district,
    this.subdistrict,
    this.postalCode,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String recipientName;
  final String phoneNumber;
  final String addressLine;
  final String province;
  final String city;
  final String? district;
  final String? subdistrict;
  final String? postalCode;
  final bool isDefault;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json['id'] as String,
    label: json['label'] as String,
    recipientName: json['recipient_name'] as String,
    phoneNumber: json['phone_number'] as String,
    addressLine: json['address_line'] as String,
    province: json['province'] as String,
    city: json['city'] as String,
    district: json['district'] as String?,
    subdistrict: json['subdistrict'] as String?,
    postalCode: json['postal_code'] as String?,
    isDefault: json['is_default'] as bool? ?? false,
  );
}

/// Shipping option defined by a store.
class ShippingOption {
  const ShippingOption({
    required this.id,
    required this.storeId,
    required this.optionName,
    required this.shippingMethod,
    required this.feeAmount,
    required this.currency,
  });

  final String id;
  final String storeId;
  final String optionName;
  final String shippingMethod;
  final int feeAmount;
  final String currency;

  factory ShippingOption.fromJson(Map<String, dynamic> json) => ShippingOption(
    id: json['id'] as String,
    storeId: json['store_id'] as String,
    optionName: json['option_name'] as String,
    shippingMethod: json['shipping_method'] as String,
    feeAmount: json['fee_amount'] as int? ?? 0,
    currency: json['currency'] as String? ?? 'IDR',
  );
}

/// Order result from trusted create_order_from_cart RPC.
class OrderResult {
  const OrderResult({required this.orderId});

  final String orderId;
}

/// Cart repository. All authorization is enforced by backend RLS;
/// this client only receives and writes eligible rows.
class CartRepository {
  const CartRepository._();

  static const CartRepository _instance = CartRepository._();
  factory CartRepository() => _instance;

  SupabaseClient get _db => SupabaseBootstrap.client;

  String? get _userId => SupabaseBootstrap.client.auth.currentUser?.id;

  /// Public read of the signed-in user id for checkout guards.
  String? get currentUserId => _userId;

  /// Returns the active cart for a user/store, creating one if none exists.
  Future<Cart> getOrCreateActiveCart({required String storeId}) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('User must be signed in');
    }

    final existing = await _db
        .from('carts')
        .select()
        .eq('user_id', userId)
        .eq('store_id', storeId)
        .eq('cart_status', 'active');

    if (existing.isNotEmpty) {
      return Cart.fromJson(existing.first);
    }

    final created = await _db
        .from('carts')
        .insert({'user_id': userId, 'store_id': storeId})
        .select()
        .single();
    return Cart.fromJson(created);
  }

  /// Adds or updates a variant quantity in the user's active cart for a store.
  Future<void> setItemQuantity({
    required String storeId,
    required String variantId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Must be greater than zero',
      );
    }

    final cart = await getOrCreateActiveCart(storeId: storeId);
    final existing = await _db
        .from('cart_items')
        .select()
        .eq('cart_id', cart.id)
        .eq('variant_id', variantId);

    if (existing.isNotEmpty) {
      final item = existing.first;
      await _db
          .from('cart_items')
          .update({
            'quantity': quantity,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', item['id'] as String);
    } else {
      await _db.from('cart_items').insert({
        'cart_id': cart.id,
        'variant_id': variantId,
        'quantity': quantity,
      });
    }
  }

  /// Removes a variant from the active cart for a store.
  Future<void> removeItem({
    required String storeId,
    required String variantId,
  }) async {
    final cart = await getOrCreateActiveCart(storeId: storeId);
    await _db
        .from('cart_items')
        .delete()
        .eq('cart_id', cart.id)
        .eq('variant_id', variantId);
  }

  /// Fetches active cart items joined with their variant price snapshots.
  /// Variant price information is NOT authoritative for checkout.
  Future<List<Map<String, dynamic>>> fetchCartItemsWithVariants({
    required String storeId,
  }) async {
    final cart = await getOrCreateActiveCart(storeId: storeId);
    final items = await _db.from('cart_items').select().eq('cart_id', cart.id);
    if (items.isEmpty) return [];

    final variantIds = items.map((i) => i['variant_id'] as String).toSet();
    final variants = await _db
        .from('product_variants')
        .select()
        .inFilter('id', variantIds.toList());

    final variantMap = {for (final v in variants) v['id'] as String: v};

    return [
      for (final item in items)
        {
          'item': CartItem.fromJson(item),
          'variant': variantMap[item['variant_id'] as String],
        },
    ];
  }

  /// Fetches shipping options for a store (delivery or pickup).
  Future<List<ShippingOption>> fetchShippingOptions(String storeId) async {
    final rows = await _db
        .from('shipping_options')
        .select()
        .eq('store_id', storeId)
        .eq('is_active', true);
    return rows.map((row) => ShippingOption.fromJson(row)).toList();
  }

  /// Fetches the user's saved addresses.
  Future<List<Address>> fetchAddresses() async {
    final userId = _userId;
    if (userId == null) return [];

    final rows = await _db.from('addresses').select().eq('user_id', userId);
    return rows.map((row) => Address.fromJson(row)).toList();
  }

  /// Creates a delivery/pickup address for the current user.
  Future<Address> saveAddress(Address address) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('User must be signed in');
    }

    final row = await _db
        .from('addresses')
        .insert({
          'user_id': userId,
          'label': address.label,
          'recipient_name': address.recipientName,
          'phone_number': address.phoneNumber,
          'address_line': address.addressLine,
          'province': address.province,
          'city': address.city,
          'district': address.district,
          'subdistrict': address.subdistrict,
          'postal_code': address.postalCode,
          'is_default': address.isDefault,
        })
        .select()
        .single();

    return Address.fromJson(row);
  }

  /// Calls the trusted RPC that atomically creates an order from the cart.
  /// Idempotency key must be unique per buyer+order attempt.
  Future<OrderResult> createOrder({
    required String storeId,
    required String idempotencyKey,
    required String addressId,
    required String shippingOptionId,
    String? buyerNote,
  }) async {
    final cart = await getOrCreateActiveCart(storeId: storeId);
    final result = await _db.rpc(
      'create_order_from_cart',
      params: {
        'p_cart_id': cart.id,
        'p_idempotency_key': idempotencyKey,
        'p_address_id': addressId,
        'p_shipping_option_id': shippingOptionId,
        'p_buyer_note': buyerNote,
      },
    );

    // The function returns a single UUID (order id) directly.
    final orderId = result as String;
    return OrderResult(orderId: orderId);
  }
}

final cartRepositoryProvider = Provider<CartRepository>(
  (_) => CartRepository(),
);
