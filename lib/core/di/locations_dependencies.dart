import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/locations/data/datasources/locations_remote_data_source.dart';
import '../../features/locations/data/repositories/locations_repository_impl.dart';
import '../../features/locations/data/datasources/geocoding_remote_data_source.dart';
import '../../features/locations/data/repositories/geocoding_repository_impl.dart';

import '../../features/locations/domain/repositories/locations_repository.dart';

import '../../features/locations/domain/usecases/location_geocoding_usecase.dart';
import '../../features/locations/domain/usecases/get_saved_locations_usecase.dart';
import '../../features/locations/domain/usecases/toggle_location_favorite_usecase.dart';
import '../../features/locations/domain/usecases/delete_location_usecase.dart';
import '../../features/locations/domain/usecases/location_operations_usecase.dart';

import '../../features/locations/presentation/controllers/saved_locations_controller.dart';
import '../../features/locations/presentation/controllers/location_operations_controller.dart';
import '../../features/locations/data/services/device_location_service.dart';

class LocationsDependencies {
  LocationsDependencies._();

  static LocationsRepository _createLocationsRepository() {
    final client = Supabase.instance.client;

    final dataSource = LocationsRemoteDataSource(client: client);

    return LocationsRepositoryImpl(remoteDataSource: dataSource);
  }

  static DeviceLocationService createDeviceLocationService() =>
    DeviceLocationService();

  static SavedLocationsController createSavedLocationsController() {
    final repository = _createLocationsRepository();

    return SavedLocationsController(
      getSavedLocationsUseCase: GetSavedLocationsUseCase(repository),
      toggleLocationFavoriteUseCase:
          ToggleLocationFavoriteUseCase(repository),
      deleteLocationUseCase: DeleteLocationUseCase(repository),
    );
  }

  static LocationOperationsController createLocationOperationsController() {
    final repository = _createLocationsRepository();

    return LocationOperationsController(
      locationOperationsUseCase: LocationOperationsUseCase(repository),
    );
  }

  static LocationGeocodingUseCase createGeocodingUseCase() =>
      LocationGeocodingUseCase(
        GeocodingRepositoryImpl(GeocodingRemoteDataSource()),
      );
}