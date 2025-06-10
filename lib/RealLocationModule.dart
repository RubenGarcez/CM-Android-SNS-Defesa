import 'package:location/location.dart';
import 'location_module.dart';

class RealLocationModule extends LocationModule {
  final Location _location = Location();

  @override
  Stream<LocationData> onLocationChanged() {
    return _location.onLocationChanged;
  }

  Future<LocationData> getCurrentLocation() async {
    return await _location.getLocation();
  }
}