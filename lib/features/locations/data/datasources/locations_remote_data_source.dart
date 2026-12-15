import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:typed_data';

class LocationsRemoteDataSource {
  final SupabaseClient client;

  LocationsRemoteDataSource({required this.client});

  String _getUserId() {
    final user = client.auth.currentUser;

    if (user == null) {
      throw Exception('Oturum açmanız gerekiyor.');
    }

    return user.id;
  }

  Future<List<Map<String, dynamic>>> getSavedLocations() async {
    final userId = _getUserId();

    final result = await client
        .from('konumlar')
        .select(
          'id, created_at, enlem, boylam, adres, konum_adi, kategori, is_favorite',
        )
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(result);
  }

  Future<List<Map<String, dynamic>>> getMapLocations() async {
    final userId = _getUserId();
    final result = await client
        .from('konumlar')
        .select('id, konum_adi, kategori, adres, enlem, boylam')
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(result);
  }

  Future<List<Map<String, dynamic>>> getMapPhotos(
    List<dynamic> locationIds,
  ) async {
    final userId = _getUserId();
    if (locationIds.isEmpty) return [];
    final result = await client
        .from('konum_fotograflari')
        .select('konum_id, foto_yolu, created_at')
        .eq('user_id', userId)
        .inFilter('konum_id', locationIds)
        .order('created_at', ascending: false);
    final photos = List<Map<String, dynamic>>.from(result);
    for (final photo in photos) {
      final path = photo['foto_yolu']?.toString();
      if (path == null || path.isEmpty) continue;
      try {
        photo['signed_url'] = await client.storage
            .from('konum-fotograflari')
            .createSignedUrl(path, 3600);
      } catch (_) {}
    }
    return photos;
  }

  Future<List<Map<String, dynamic>>> getLocationPhotos(
    dynamic locationId,
  ) async {
    final userId = _getUserId();
    final result = await client
        .from('konum_fotograflari')
        .select()
        .eq('konum_id', locationId)
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    final photos = List<Map<String, dynamic>>.from(result);
    for (final photo in photos) {
      final path = photo['foto_yolu']?.toString();
      if (path != null && path.isNotEmpty) {
        try {
          photo['signed_url'] = await client.storage
              .from('konum-fotograflari')
              .createSignedUrl(path, 60 * 60);
        } catch (_) {
          photo.remove('signed_url');
        }
      }
    }
    return photos;
  }

  Future<Map<String, dynamic>?> getLocation(dynamic locationId) async {
    final userId = _getUserId();
    final result = await client
        .from('konumlar')
        .select()
        .eq('id', locationId)
        .eq('user_id', userId)
        .maybeSingle();
    return result == null ? null : Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> createLocation(
    Map<String, dynamic> values,
  ) async {
    final userId = _getUserId();
    final result = await client
        .from('konumlar')
        .insert({...values, 'user_id': userId})
        .select()
        .single();
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>?> updateLocation({
    required dynamic locationId,
    required Map<String, dynamic> values,
  }) async {
    final userId = _getUserId();
    final result = await client
        .from('konumlar')
        .update(values)
        .eq('id', locationId)
        .eq('user_id', userId)
        .select()
        .maybeSingle();
    return result == null ? null : Map<String, dynamic>.from(result);
  }

  Future<void> addLocationPhoto({
    required dynamic locationId,
    required String bucket,
    required String path,
    required List<int> bytes,
    required String contentType,
  }) async {
    final userId = _getUserId();
    await client.storage
        .from(bucket)
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );
    try {
      await client.from('konum_fotograflari').insert({
        'konum_id': locationId,
        'user_id': userId,
        'foto_yolu': path,
      });
    } catch (_) {
      try {
        await client.storage.from(bucket).remove([path]);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> deletePhoto({
    required dynamic photoId,
    required String bucket,
    required String path,
  }) async {
    final userId = _getUserId();
    await client
        .from('konum_fotograflari')
        .delete()
        .eq('id', photoId)
        .eq('user_id', userId);
    try {
      await client.storage.from(bucket).remove([path]);
    } catch (_) {
      // Keep the existing UI behavior after the database row is deleted.
    }
  }

  Future<void> updateFavorite({
    required dynamic locationId,
    required bool isFavorite,
  }) async {
    final userId = _getUserId();

    await client
        .from('konumlar')
        .update({'is_favorite': isFavorite})
        .eq('id', locationId)
        .eq('user_id', userId);
  }

  Future<void> deleteLocation({required dynamic locationId}) async {
    final userId = _getUserId();

    await client
        .from('konumlar')
        .delete()
        .eq('id', locationId)
        .eq('user_id', userId);
  }
}
