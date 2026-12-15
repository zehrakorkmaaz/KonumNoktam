import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingRemoteDataSource {
  GeocodingRemoteDataSource({http.Client? client})
    : _client = client ?? http.Client();
  final http.Client _client;
  static const _headers = {'User-Agent': 'KonumUygulamasi/1.0'};

  Future<Map<String, dynamic>> photonSearch(String query, LatLng center) async {
    final uri = Uri.https('photon.komoot.io', '/api/', {
      'q': query,
      'limit': '8',
      'lang': 'tr',
      'lat': center.latitude.toString(),
      'lon': center.longitude.toString(),
      'zoom': '8',
    });
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 3));
    if (response.statusCode != 200) {
      throw Exception('Photon HTTP yanıtı: ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<List<dynamic>> nominatimSearch(String query, String viewbox) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': query,
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '8',
      'countrycodes': 'tr',
      'accept-language': 'tr',
      'viewbox': viewbox,
      'bounded': '0',
    });
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) {
      throw Exception('Nominatim HTTP yanıtı: ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  }

  Future<Map<String, dynamic>> reverseGeocode(LatLng position) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': position.latitude.toString(),
      'lon': position.longitude.toString(),
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'tr',
    });
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Adres servisi yanıt vermedi.');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProvinces() async {
    final response = await _client.get(
      Uri.parse('https://turkiyeapi.dev/api/v1/provinces'),
    );
    if (response.statusCode != 200) {
      throw Exception('İl verileri alınamadı: ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('İl verisi beklenen biçimde değil.');
    }
    return decoded;
  }
}
