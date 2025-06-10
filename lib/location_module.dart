import 'package:location/location.dart';

abstract class LocationModule {
  final Location _location = Location();

  Stream<LocationData> onLocationChanged() {
    return _location.onLocationChanged;
  }

  Future<LocationData> getCurrentLocation() async {
    return await _location.getLocation();
  }
}