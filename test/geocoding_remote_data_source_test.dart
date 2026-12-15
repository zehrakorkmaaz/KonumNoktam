import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:konum_uygulamasi/features/locations/data/datasources/geocoding_remote_data_source.dart';

void main() {
  test(
    'Photon request keeps search parameters and decodes its response',
    () async {
      late Uri requestedUri;
      final source = GeocodingRemoteDataSource(
        client: MockClient((request) async {
          requestedUri = request.url;
          return http.Response(
            jsonEncode({'features': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final result = await source.photonSearch('Ankara', const LatLng(39, 35));

      expect(result['features'], isEmpty);
      expect(requestedUri.host, 'photon.komoot.io');
      expect(requestedUri.queryParameters['q'], 'Ankara');
      expect(requestedUri.queryParameters['lang'], 'tr');
      expect(requestedUri.queryParameters['lat'], '39.0');
    },
  );

  test('Nominatim search and reverse geocoding decode JSON payloads', () async {
    final source = GeocodingRemoteDataSource(
      client: MockClient((request) async {
        if (request.url.path == '/search') {
          return http.Response('[{"lat":"39","lon":"35"}]', 200);
        }
        return http.Response('{"address":{"city":"Ankara"}}', 200);
      }),
    );

    final results = await source.nominatimSearch('Ankara', '1,2,3,4');
    final reverse = await source.reverseGeocode(const LatLng(39, 35));

    expect(results, hasLength(1));
    expect(reverse['address'], {'city': 'Ankara'});
  });
}
