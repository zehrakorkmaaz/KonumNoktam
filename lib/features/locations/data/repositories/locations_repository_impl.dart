import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/repositories/locations_repository.dart';
import '../datasources/locations_remote_data_source.dart';

class LocationsRepositoryImpl implements LocationsRepository {
  LocationsRepositoryImpl({required this.remoteDataSource});
  final LocationsRemoteDataSource remoteDataSource;

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PostgrestException catch (error) {
      throw AppException(error.message);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getSavedLocations() =>
      _guard(remoteDataSource.getSavedLocations);
  @override
  Future<List<Map<String, dynamic>>> getMapLocations() =>
      _guard(remoteDataSource.getMapLocations);
  @override
  Future<List<Map<String, dynamic>>> getMapPhotos(List<dynamic> ids) =>
      _guard(() => remoteDataSource.getMapPhotos(ids));
  @override
  Future<List<Map<String, dynamic>>> getLocationPhotos(dynamic id) =>
      _guard(() => remoteDataSource.getLocationPhotos(id));
  @override
  Future<Map<String, dynamic>?> getLocation(dynamic id) =>
      _guard(() => remoteDataSource.getLocation(id));
  @override
  Future<Map<String, dynamic>> createLocation(Map<String, dynamic> values) =>
      _guard(() => remoteDataSource.createLocation(values));
  @override
  Future<Map<String, dynamic>?> updateLocation({
    required dynamic locationId,
    required Map<String, dynamic> values,
  }) => _guard(
    () =>
        remoteDataSource.updateLocation(locationId: locationId, values: values),
  );
  @override
  Future<void> addLocationPhoto({
    required dynamic locationId,
    required String bucket,
    required String path,
    required List<int> bytes,
    required String contentType,
  }) => _guard(
    () => remoteDataSource.addLocationPhoto(
      locationId: locationId,
      bucket: bucket,
      path: path,
      bytes: bytes,
      contentType: contentType,
    ),
  );
  @override
  Future<void> deletePhoto({
    required dynamic photoId,
    required String bucket,
    required String path,
  }) => _guard(
    () => remoteDataSource.deletePhoto(
      photoId: photoId,
      bucket: bucket,
      path: path,
    ),
  );
  @override
  Future<void> updateFavorite({
    required dynamic locationId,
    required bool isFavorite,
  }) => _guard(
    () => remoteDataSource.updateFavorite(
      locationId: locationId,
      isFavorite: isFavorite,
    ),
  );
  @override
  Future<void> deleteLocation({required dynamic locationId}) =>
      _guard(() => remoteDataSource.deleteLocation(locationId: locationId));
}
