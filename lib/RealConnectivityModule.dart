import 'package:connectivity_plus/connectivity_plus.dart';
import 'connectivity_module.dart';

class RealConnectivityModule implements ConnectivityModule {
  @override
  Future<bool> checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    return result == ConnectivityResult.mobile || result == ConnectivityResult.wifi;
  }
}