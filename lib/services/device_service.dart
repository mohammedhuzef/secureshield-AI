import 'package:device_info_plus/device_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';

class DeviceService {
  final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();
  final Battery _battery = Battery();
  final Connectivity _connectivity = Connectivity();

  Future<Map<String, dynamic>> getDeviceInfo() async {
    Map<String, dynamic> deviceData = {};

    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfoPlugin.androidInfo;
        deviceData = {
          'device_id': androidInfo.id,
          'android_version': androidInfo.version.release,
          'brand': androidInfo.brand,
          'model': androidInfo.model,
          'patch_level': androidInfo.version.securityPatch,
        };
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfoPlugin.iosInfo;
        deviceData = {
          'device_id': iosInfo.identifierForVendor,
          'android_version': iosInfo.systemVersion, // Using key 'android_version' for backend compatibility
          'brand': 'Apple',
          'model': iosInfo.model,
          'patch_level': 'N/A',
        };
      }
    } catch (e) {
      print('Failed to get device info: $e');
    }

    return deviceData;
  }

  Future<int> getBatteryLevel() async {
    try {
      return await _battery.batteryLevel;
    } catch (e) {
      return -1;
    }
  }

  Future<String> getNetworkStatus() async {
    try {
      final List<ConnectivityResult> connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.mobile)) {
        return 'Mobile Network';
      } else if (connectivityResult.contains(ConnectivityResult.wifi)) {
        return 'WiFi';
      } else if (connectivityResult.contains(ConnectivityResult.none)) {
        return 'No Connection';
      }
      return 'Unknown';
    } catch (e) {
      return 'Error checking network';
    }
  }
}
