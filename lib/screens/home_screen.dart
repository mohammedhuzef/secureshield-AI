import 'package:flutter/material.dart';
import '../services/device_service.dart';
import '../services/app_scanner_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DeviceService _deviceService = DeviceService();
  final AppScannerService _appScannerService = AppScannerService();
  
  Map<String, dynamic> _deviceInfo = {};
  int _batteryLevel = -1;
  String _networkStatus = 'Loading...';
  bool _isLoading = true;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _fetchDeviceData();
  }

  Future<void> _fetchDeviceData() async {
    setState(() => _isLoading = true);
    
    final info = await _deviceService.getDeviceInfo();
    final battery = await _deviceService.getBatteryLevel();
    final network = await _deviceService.getNetworkStatus();
    
    setState(() {
      _deviceInfo = info;
      _batteryLevel = battery;
      _networkStatus = network;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDeviceData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Card(
            child: ListTile(
              title: Text('Security Score', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              trailing: Text('92%', style: TextStyle(fontSize: 24, color: Colors.green)),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Device Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text('Model: ${_deviceInfo['brand'] ?? ''} ${_deviceInfo['model'] ?? 'Unknown'}'),
                  Text('OS Version: Android ${_deviceInfo['android_version'] ?? 'Unknown'}'),
                  Text('Security Patch: ${_deviceInfo['patch_level'] ?? 'Unknown'}'),
                  Text('Battery: ${_batteryLevel != -1 ? '$_batteryLevel%' : 'Unknown'}'),
                  Text('Network: $_networkStatus'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Threats Found'),
              trailing: const Text('0', style: TextStyle(fontSize: 18)),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Permission Alerts'),
              trailing: const Text('2', style: TextStyle(fontSize: 18, color: Colors.orange)),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _isScanning ? null : () async {
              setState(() => _isScanning = true);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scanning installed apps...')));
              
              await _appScannerService.scanAndUploadApps();
              
              setState(() => _isScanning = false);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scan complete!')));
              }
            },
            icon: _isScanning ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.security),
            label: Text(_isScanning ? 'Scanning...' : 'Scan Apps & Upload'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          )
        ],
      ),
    );
  }
}
