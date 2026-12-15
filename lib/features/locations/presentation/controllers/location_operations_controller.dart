
import '../../domain/usecases/location_operations_usecase.dart';

class LocationOperationsController {
  final LocationOperationsUseCase locationOperationsUseCase;

  LocationOperationsController({
    required this.locationOperationsUseCase,
  });

  Future<List<Map<String, dynamic>>> getMapLocations() =>
      locationOperationsUseCase.getMapLocations();

  Future<List<Map<String, dynamic>>> getMapPhotos(List<dynamic> ids) =>
      locationOperationsUseCase.getMapPhotos(ids);

  Future<List<Map<String, dynamic>>> getLocationPhotos(dynamic id) =>
      locationOperationsUseCase.getLocationPhotos(id);

  Future<Map<String, dynamic>?> getLocation(dynamic id) =>
      locationOperationsUseCase.getLocation(id);

  Future<Map<String, dynamic>> createLocation(
    Map<String, dynamic> values,
  ) =>
      locationOperationsUseCase.createLocation(values);

  Future<Map<String, dynamic>?> updateLocation({
    required dynamic locationId,
    required Map<String, dynamic> values,
  }) =>
      locationOperationsUseCase.updateLocation(
        locationId: locationId,
        values: values,
      );

  Future<void> addLocationPhoto({
    required dynamic locationId,
    required String bucket,
    required String path,
    required List<int> bytes,
    required String contentType,
  }) =>
      locationOperationsUseCase.addLocationPhoto(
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
  }) =>
      locationOperationsUseCase.deletePhoto(
        photoId: photoId,
        bucket: bucket,
        path: path,
      );
}
