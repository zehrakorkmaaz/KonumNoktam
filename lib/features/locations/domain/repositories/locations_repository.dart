abstract class LocationsRepository {
  Future<List<Map<String, dynamic>>> getSavedLocations();
  Future<List<Map<String, dynamic>>> getMapLocations();
  Future<List<Map<String, dynamic>>> getMapPhotos(List<dynamic> locationIds);
  Future<List<Map<String, dynamic>>> getLocationPhotos(dynamic locationId);
  Future<Map<String, dynamic>?> getLocation(dynamic locationId);
  Future<Map<String, dynamic>> createLocation(Map<String, dynamic> values);
  Future<Map<String, dynamic>?> updateLocation({
    required dynamic locationId,
    required Map<String, dynamic> values,
  });
  Future<void> addLocationPhoto({
    required dynamic locationId,
    required String bucket,
    required String path,
    required List<int> bytes,
    required String contentType,
  });
  Future<void> deletePhoto({
    required dynamic photoId,
    required String bucket,
    required String path,
  });

  Future<void> updateFavorite({
    required dynamic locationId,
    required bool isFavorite,
  });

  Future<void> deleteLocation({required dynamic locationId});
}
