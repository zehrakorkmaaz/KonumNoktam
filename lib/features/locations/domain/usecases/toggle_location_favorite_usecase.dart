import '../repositories/locations_repository.dart';

class ToggleLocationFavoriteUseCase {
  final LocationsRepository repository;

  ToggleLocationFavoriteUseCase(this.repository);

  Future<void> call({required dynamic locationId, required bool isFavorite}) {
    return repository.updateFavorite(
      locationId: locationId,
      isFavorite: isFavorite,
    );
  }
}
