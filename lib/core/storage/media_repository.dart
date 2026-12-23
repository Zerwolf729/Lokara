import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/supabase_client.dart';

/// Approved Storage buckets (spec 03 §13).
enum MediaBucket {
  productMedia('product-media'),
  storeMedia('store-media'),
  sellerVerification('seller-verification'),
  reviewEvidence('review-evidence');

  const MediaBucket(this.bucketName);

  final String bucketName;
}

/// Storage media repository. Uploads/deletes are authorized by Storage RLS;
/// the client never holds service credentials.
class MediaRepository {
  const MediaRepository._();

  static const MediaRepository _instance = MediaRepository._();
  factory MediaRepository() => _instance;

  SupabaseClient get _db => SupabaseBootstrap.client;

  /// Uploads bytes to a bucket path such as `products/<id>/image.jpg`.
  /// Returns the storage path (not a public URL) as stored in the database.
  Future<String> upload({
    required MediaBucket bucket,
    required String path,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    await _db.storage
        .from(bucket.bucketName)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return path;
  }

  /// Removes an object by storage path.
  Future<void> remove({
    required MediaBucket bucket,
    required String path,
  }) async {
    await _db.storage.from(bucket.bucketName).remove([path]);
  }

  /// Creates a signed URL for a private object, valid for the given duration.
  Future<String> signedUrl({
    required MediaBucket bucket,
    required String path,
    Duration expiresIn = const Duration(minutes: 15),
  }) {
    return _db.storage
        .from(bucket.bucketName)
        .createSignedUrl(path, expiresIn.inSeconds);
  }
}

final mediaRepositoryProvider = Provider<MediaRepository>(
  (_) => MediaRepository(),
);
