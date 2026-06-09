import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';

class StorageService {
  const StorageService(this._client);

  final SupabaseClient _client;

  Future<String> uploadMedia({
    required String bucket,
    required String path,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  Future<String> uploadPlaceImage({
    required String placeId,
    required String fileName,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) {
    return uploadMedia(
      bucket: AppConstants.mediaBucket,
      path: 'places/$placeId/$fileName',
      bytes: bytes,
      contentType: contentType,
    );
  }

  Future<String> uploadRouteAsset({
    required String routeId,
    required String fileName,
    required Uint8List bytes,
    String contentType = 'application/octet-stream',
  }) {
    return uploadMedia(
      bucket: AppConstants.routeFilesBucket,
      path: 'routes/$routeId/$fileName',
      bytes: bytes,
      contentType: contentType,
    );
  }
}
