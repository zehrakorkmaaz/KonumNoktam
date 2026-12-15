import '../repositories/locations_repository.dart';

class DeleteLocationUseCase {
  final LocationsRepository repository;

  DeleteLocationUseCase(this.repository);

  Future<void> call({required dynamic locationId}) {
    return repository.deleteLocation(locationId: locationId);
  }
}
