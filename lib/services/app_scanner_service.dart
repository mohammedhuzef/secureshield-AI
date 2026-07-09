import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'device_service.dart';

class AppScannerService {
  final DeviceService _deviceService = DeviceService();

  Future<void> scanAndUploadApps() async {
    try {
      // Get device ID to associate the apps with this device
      final deviceInfo = await _deviceService.getDeviceInfo();
      final String deviceId = deviceInfo['device_id'] ?? 'unknown_device';

      // Get installed apps from the OS
      // Note: In a real environment, you might want to exclude system apps
      List<AppInfo> apps = await InstalledApps.getInstalledApps(excludeSystemApps: true);

      List<Map<String, dynamic>> appsToUpload = [];

      for (var app in apps) {
        appsToUpload.add({
          "package_name": app.packageName,
          "app_name": app.name,
          "version": app.versionName ?? "1.0",
          "permissions": [], // This package doesn't expose permissions, sending empty list for now
        });
      }

      // Send to backend
      final url = Uri.parse('http://10.0.2.2:8000/api/apps'); // Adjust URL for real device (10.0.2.2 for Android Emulator)
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "device_id": deviceId,
          "apps": appsToUpload,
        }),
      );

      if (response.statusCode == 200) {
        print("Successfully uploaded ${appsToUpload.length} apps.");
      } else {
        print("Failed to upload apps: ${response.statusCode}");
      }
    } catch (e) {
      print("Error scanning apps: $e");
    }
  }
}
