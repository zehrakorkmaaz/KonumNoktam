
import 'package:geolocator/geolocator.dart';

enum DeviceLocationStatus {
  success,
  serviceDisabled,
  permissionDenied,
}

class DeviceLocationResult {
  final DeviceLocationStatus status;
  final Position? position;

  const DeviceLocationResult({
    required this.status,
    this.position,
  });
}

class DeviceLocationService {
  Future<DeviceLocationResult> getCurrentLocation() async {
    final servisAcik = await Geolocator.isLocationServiceEnabled();

    if (!servisAcik) {
      return const DeviceLocationResult(
        status: DeviceLocationStatus.serviceDisabled,
      );
    }

    LocationPermission izin = await Geolocator.checkPermission();

    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }

    if (izin == LocationPermission.denied ||
        izin == LocationPermission.deniedForever) {
      return const DeviceLocationResult(
        status: DeviceLocationStatus.permissionDenied,
      );
    }

    final position = await Geolocator.getCurrentPosition();

    return DeviceLocationResult(
      status: DeviceLocationStatus.success,
      position: position,
    );
  }
}
