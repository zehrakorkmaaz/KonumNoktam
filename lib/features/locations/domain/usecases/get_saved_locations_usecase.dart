import '../repositories/locations_repository.dart';

class GetSavedLocationsUseCase {
  final LocationsRepository repository;

  GetSavedLocationsUseCase(this.repository);

  Future<List<Map<String, dynamic>>> call() {
    return repository.getSavedLocations();
  }
}
