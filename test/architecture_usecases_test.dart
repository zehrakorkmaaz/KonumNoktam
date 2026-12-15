import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:konum_uygulamasi/features/auth/domain/entities/auth_user.dart';
import 'package:konum_uygulamasi/features/auth/domain/repositories/auth_repository.dart';
import 'package:konum_uygulamasi/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:konum_uygulamasi/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:konum_uygulamasi/features/locations/domain/repositories/geocoding_repository.dart';
import 'package:konum_uygulamasi/features/locations/domain/usecases/location_geocoding_usecase.dart';
import 'package:konum_uygulamasi/features/locations/domain/usecases/location_operations_usecase.dart';
import 'package:konum_uygulamasi/features/locations/domain/repositories/locations_repository.dart';
import 'package:konum_uygulamasi/features/locations/domain/usecases/delete_location_usecase.dart';
import 'package:konum_uygulamasi/features/locations/domain/usecases/get_saved_locations_usecase.dart';
import 'package:konum_uygulamasi/features/locations/domain/usecases/toggle_location_favorite_usecase.dart';
import 'package:konum_uygulamasi/features/profile/domain/repositories/profile_repository.dart';
import 'package:konum_uygulamasi/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:konum_uygulamasi/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:konum_uygulamasi/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:konum_uygulamasi/features/profile/domain/usecases/save_profile_usecase.dart';

void main() {
  test('saved locations use case returns repository results', () async {
    final repository = _LocationsRepositoryFake();
    final result = await GetSavedLocationsUseCase(repository)();
    expect(result, same(repository.locations));
  });

  test('favorite and delete use cases forward their arguments', () async {
    final repository = _LocationsRepositoryFake();
    await ToggleLocationFavoriteUseCase(repository)(
      locationId: 7,
      isFavorite: true,
    );
    await DeleteLocationUseCase(repository)(locationId: 9);
    expect(repository.favoriteCall, (7, true));
    expect(repository.deletedId, 9);
  });

  test('profile use cases get and save profile data', () async {
    final repository = _ProfileRepositoryFake();
    expect(await GetProfileUseCase(repository)(), {'full_name': 'Ada'});
    await SaveProfileUseCase(repository)(
      name: 'Ada',
      phone: '123',
      avatarIcon: 'star',
    );
    expect(repository.saved, ('Ada', '123', 'star'));
  });

  test('location operations forward create and photo changes', () async {
    final repository = _LocationsRepositoryFake();
    final operations = LocationOperationsUseCase(repository);
    await operations.createLocation({'konum_adi': 'Ev'});
    await operations.addLocationPhoto(
      locationId: 4,
      bucket: 'photos',
      path: '4/a.jpg',
      bytes: [1, 2],
      contentType: 'image/jpeg',
    );
    expect(repository.created, {'konum_adi': 'Ev'});
    expect(repository.addedPhoto, (4, 'photos', '4/a.jpg'));
  });

  test('geocoding use case delegates all remote search forms', () async {
    final repository = _GeocodingRepositoryFake();
    final useCase = LocationGeocodingUseCase(repository);
    final center = LatLng(39, 35);
    await useCase.photonSearch('Ankara', center);
    await useCase.nominatimSearch('Ankara', '1,2,3,4');
    await useCase.reverseGeocode(center);
    await useCase.getProvinces();
    expect(repository.calls, ['photon', 'nominatim', 'reverse', 'provinces']);
  });

  test('auth use cases expose session user and change password', () async {
    final repository = _AuthRepositoryFake();
    expect(GetCurrentUserUseCase(repository)()?.id, 'user-1');
    await ChangePasswordUseCase(repository)(
      currentPassword: 'old',
      newPassword: 'new',
    );
    expect(repository.passwords, ('old', 'new'));
  });

  test('profile repository forwards operations to its data source', () async {
    final source = _ProfileDataSourceFake();
    final repository = ProfileRepositoryImpl(source);
    expect(await repository.getProfile(), {'full_name': 'Data'});
    await repository.saveProfile(name: 'A', phone: 'B', avatarIcon: 'C');
    expect(source.saved, ('A', 'B', 'C'));
  });
}

class _LocationsRepositoryFake implements LocationsRepository {
  final locations = <Map<String, dynamic>>[
    {'id': 1, 'konum_adi': 'Ev'},
  ];
  (dynamic, bool)? favoriteCall;
  dynamic deletedId;
  Map<String, dynamic>? created;
  (dynamic, String, String)? addedPhoto;

  @override
  Future<List<Map<String, dynamic>>> getSavedLocations() async => locations;
  @override
  Future<void> updateFavorite({
    required dynamic locationId,
    required bool isFavorite,
  }) async {
    favoriteCall = (locationId, isFavorite);
  }

  @override
  Future<void> deleteLocation({required dynamic locationId}) async {
    deletedId = locationId;
  }

  @override
  Future<Map<String, dynamic>> createLocation(
    Map<String, dynamic> values,
  ) async {
    created = values;
    return values;
  }

  @override
  Future<void> addLocationPhoto({
    required dynamic locationId,
    required String bucket,
    required String path,
    required List<int> bytes,
    required String contentType,
  }) async {
    addedPhoto = (locationId, bucket, path);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GeocodingRepositoryFake implements GeocodingRepository {
  final calls = <String>[];
  @override
  Future<Map<String, dynamic>> photonSearch(String query, LatLng center) async {
    calls.add('photon');
    return {};
  }

  @override
  Future<List<dynamic>> nominatimSearch(String query, String viewbox) async {
    calls.add('nominatim');
    return [];
  }

  @override
  Future<Map<String, dynamic>> reverseGeocode(LatLng position) async {
    calls.add('reverse');
    return {};
  }

  @override
  Future<Map<String, dynamic>> getProvinces() async {
    calls.add('provinces');
    return {};
  }
}

class _AuthRepositoryFake implements AuthRepository {
  (String, String)? passwords;
  @override
  AuthUser? getCurrentUser() => const AuthUser(id: 'user-1');
  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    passwords = (currentPassword, newPassword);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ProfileRepositoryFake implements ProfileRepository {
  (String, String, String)? saved;
  @override
  Future<Map<String, dynamic>?> getProfile() async => {'full_name': 'Ada'};
  @override
  Future<void> saveProfile({
    required String name,
    required String phone,
    required String avatarIcon,
  }) async {
    saved = (name, phone, avatarIcon);
  }
}

class _ProfileDataSourceFake implements ProfileRemoteDataSource {
  (String, String, String)? saved;
  @override
  Future<Map<String, dynamic>?> getProfile() async => {'full_name': 'Data'};
  @override
  Future<void> saveProfile({
    required String name,
    required String phone,
    required String avatarIcon,
  }) async {
    saved = (name, phone, avatarIcon);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
