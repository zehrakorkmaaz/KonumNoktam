import 'package:latlong2/latlong.dart';

import '../repositories/geocoding_repository.dart';

class LocationGeocodingUseCase {
  LocationGeocodingUseCase(this.repository);
  final GeocodingRepository repository;
  Future<Map<String, dynamic>> photonSearch(String query, LatLng center) =>
      repository.photonSearch(query, center);
  Future<List<dynamic>> nominatimSearch(String query, String viewbox) =>
      repository.nominatimSearch(query, viewbox);
  Future<Map<String, dynamic>> reverseGeocode(LatLng position) =>
      repository.reverseGeocode(position);
  Future<Map<String, dynamic>> getProvinces() => repository.getProvinces();
}
