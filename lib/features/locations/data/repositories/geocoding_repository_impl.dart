import 'package:latlong2/latlong.dart';

import '../../domain/repositories/geocoding_repository.dart';
import '../datasources/geocoding_remote_data_source.dart';

class GeocodingRepositoryImpl implements GeocodingRepository {
  GeocodingRepositoryImpl(this.dataSource);
  final GeocodingRemoteDataSource dataSource;
  @override
  Future<Map<String, dynamic>> photonSearch(String query, LatLng center) =>
      dataSource.photonSearch(query, center);
  @override
  Future<List<dynamic>> nominatimSearch(String query, String viewbox) =>
      dataSource.nominatimSearch(query, viewbox);
  @override
  Future<Map<String, dynamic>> reverseGeocode(LatLng position) =>
      dataSource.reverseGeocode(position);
  @override
  Future<Map<String, dynamic>> getProvinces() => dataSource.getProvinces();
}
