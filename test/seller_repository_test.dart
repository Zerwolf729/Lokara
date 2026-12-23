import 'package:flutter_test/flutter_test.dart';
import 'package:lokara/features/seller/seller_repository.dart';

void main() {
  group('SellerStore', () {
    test('parses store JSON with defaults', () {
      final store = SellerStore.fromJson({
        'id': 's1',
        'owner_id': 'u1',
        'name': 'Toko Lokara',
        'slug': 'toko-lokara',
        'store_status': 'active',
        'verification_status': 'verified',
        'description': 'Deskripsi toko',
      });

      expect(store.name, 'Toko Lokara');
      expect(store.slug, 'toko-lokara');
      expect(store.storeStatus, 'active');
      expect(store.verificationStatus, 'verified');
      expect(store.description, 'Deskripsi toko');
    });
  });

  group('SellerProduct', () {
    test('parses product JSON with defaults', () {
      final product = SellerProduct.fromJson({
        'id': 'p1',
        'store_id': 's1',
        'name': 'Kopi',
        'slug': 'kopi',
        'product_status': 'draft',
        'moderation_status': 'pending',
      });

      expect(product.productStatus, 'draft');
      expect(product.moderationStatus, 'pending');
      expect(product.description, isNull);
    });
  });
}
