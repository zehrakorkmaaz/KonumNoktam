import 'package:latlong2/latlong.dart';

abstract class GeocodingRepository {
  Future<Map<String, dynamic>> photonSearch(String query, LatLng center);
  Future<List<dynamic>> nominatimSearch(String query, String viewbox);
  Future<Map<String, dynamic>> reverseGeocode(LatLng position);
  Future<Map<String, dynamic>> getProvinces();
}
