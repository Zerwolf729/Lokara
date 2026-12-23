/// Product summary used by catalog and discovery surfaces.
class Product {
  const Product({
    required this.id,
    required this.storeId,
    required this.name,
    required this.slug,
    this.description,
    required this.productStatus,
    required this.moderationStatus,
    this.categoryId,
    this.storeName,
  });

  final String id;
  final String storeId;
  final String? categoryId;
  final String name;
  final String slug;
  final String? description;
  final String productStatus;
  final String moderationStatus;
  final String? storeName;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    storeId: json['store_id'] as String,
    categoryId: json['category_id'] as String?,
    name: json['name'] as String,
    slug: json['slug'] as String,
    description: json['description'] as String?,
    productStatus: json['product_status'] as String? ?? 'draft',
    moderationStatus: json['moderation_status'] as String? ?? 'pending',
    storeName: json['stores'] is Map<String, dynamic>
        ? json['stores']['name'] as String?
        : json['store_name'] as String?,
  );

  bool get isPurchasable =>
      productStatus == 'active' && moderationStatus == 'approved';
}

/// Variant (purchasing unit) with current price snapshot.
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.productId,
    required this.sku,
    required this.variantName,
    required this.priceAmount,
    required this.currency,
    required this.variantStatus,
  });

  final String id;
  final String productId;
  final String sku;
  final String variantName;
  final int priceAmount;
  final String currency;
  final String variantStatus;

  factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
    id: json['id'] as String,
    productId: json['product_id'] as String,
    sku: json['sku'] as String,
    variantName: json['variant_name'] as String,
    priceAmount: (json['price_amount'] as num).toInt(),
    currency: json['currency'] as String? ?? 'IDR',
    variantStatus: json['variant_status'] as String? ?? 'active',
  );
}
