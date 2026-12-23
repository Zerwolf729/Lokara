import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/product.dart';
import '../../core/network/supabase_client.dart';

/// Public catalog repository. Reads exposed tables via Data API.
/// All authorization is enforced by backend RLS; the client only
/// receives eligible rows.
class CatalogRepository {
  const CatalogRepository._();

  static const CatalogRepository _instance = CatalogRepository._();
  factory CatalogRepository() => _instance;

  SupabaseClient get _db => SupabaseBootstrap.client;

  Future<List<Product>> fetchPublishedProducts({int limit = 20}) async {
    final response = await _db
        .from('products')
        .select('*, stores(name)')
        .eq('product_status', 'active')
        .eq('moderation_status', 'approved')
        .limit(limit);
    return (response as List)
        .map((row) => Product.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductVariant>> fetchVariantsForProduct(String productId) async {
    final response = await _db
        .from('product_variants')
        .select()
        .eq('product_id', productId)
        .eq('variant_status', 'active');
    return (response as List)
        .map((row) => ProductVariant.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (_) => CatalogRepository(),
);
