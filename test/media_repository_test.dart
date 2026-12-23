import 'package:flutter_test/flutter_test.dart';
import 'package:lokara/core/storage/media_repository.dart';

void main() {
  group('MediaBucket', () {
    test('bucket names match approved spec identifiers', () {
      expect(MediaBucket.productMedia.bucketName, 'product-media');
      expect(MediaBucket.storeMedia.bucketName, 'store-media');
      expect(MediaBucket.sellerVerification.bucketName, 'seller-verification');
      expect(MediaBucket.reviewEvidence.bucketName, 'review-evidence');
    });
  });
}
