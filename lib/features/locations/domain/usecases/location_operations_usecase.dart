import '../repositories/locations_repository.dart';

/// Coordinates location operations which are shared by map, forms and detail UI.
class LocationOperationsUseCase {
  LocationOperationsUseCase(this.repository);
  final LocationsRepository repository;

  Future<List<Map<String, dynamic>>> getMapLocations() =>
      repository.getMapLocations();
  Future<List<Map<String, dynamic>>> getMapPhotos(List<dynamic> ids) =>
      repository.getMapPhotos(ids);
  Future<List<Map<String, dynamic>>> getLocationPhotos(dynamic id) =>
      repository.getLocationPhotos(id);
  Future<Map<String, dynamic>?> getLocation(dynamic id) =>
      repository.getLocation(id);
  Future<Map<String, dynamic>> createLocation(Map<String, dynamic> values) =>
      repository.createLocation(values);
  Future<Map<String, dynamic>?> updateLocation({
    required dynamic locationId,
    required Map<String, dynamic> values,
  }) => repository.updateLocation(locationId: locationId, values: values);
  Future<void> addLocationPhoto({
    required dynamic locationId,
    required String bucket,
    required String path,
    required List<int> bytes,
    required String contentType,
  }) => repository.addLocationPhoto(
    locationId: locationId,
    bucket: bucket,
    path: path,
    bytes: bytes,
    contentType: contentType,
  );
  Future<void> deletePhoto({
    required dynamic photoId,
    required String bucket,
    required String path,
  }) => repository.deletePhoto(photoId: photoId, bucket: bucket, path: path);
}
