import '../../domain/usecases/get_saved_locations_usecase.dart';
import '../../domain/usecases/toggle_location_favorite_usecase.dart';
import '../../domain/usecases/delete_location_usecase.dart';

class SavedLocationsController {
  final GetSavedLocationsUseCase getSavedLocationsUseCase;
  final ToggleLocationFavoriteUseCase toggleLocationFavoriteUseCase;
  final DeleteLocationUseCase deleteLocationUseCase;

  SavedLocationsController({
    required this.getSavedLocationsUseCase,
    required this.toggleLocationFavoriteUseCase,
    required this.deleteLocationUseCase,
  });

  Future<List<Map<String, dynamic>>> getSavedLocations() {
    return getSavedLocationsUseCase();
  }

  Future<void> toggleFavorite({
    required dynamic locationId,
    required bool isFavorite,
  }) {
    return toggleLocationFavoriteUseCase(
      locationId: locationId,
      isFavorite: isFavorite,
    );
  }

  Future<void> deleteLocation({required dynamic locationId}) {
    return deleteLocationUseCase(locationId: locationId);
  }
}