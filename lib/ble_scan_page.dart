import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'device_control_page.dart';

class BleScanPage extends StatefulWidget {
  const BleScanPage({super.key});

  @override
  State<BleScanPage> createState() => _BleScanPageState();
}

class _BleScanPageState extends State<BleScanPage> {

  List<ScanResult> scanResults = [];
  String? pairedDeviceId;
  bool isScanning = false;

  StreamSubscription? scanSubscription;

  @override
  void initState() {
    super.initState();
    loadPairedDevice();
  }

  // ---------------- LOAD SAVED DEVICE ----------------

  Future<void> loadPairedDevice() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      pairedDeviceId = prefs.getString("saved_device");
    });
  }

  // ---------------- CLEAR SAVED DEVICE ----------------

  Future<void> clearPairedDevice() async {

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("saved_device");

    setState(() {
      pairedDeviceId = null;
    });

  }

  // ---------------- START SCAN ----------------

  void startScan() async {

    scanResults.clear();

    setState(() {
      isScanning = true;
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 6));

    scanSubscription?.cancel();

    scanSubscription = FlutterBluePlus.scanResults.listen((results) {

      Map<String, ScanResult> uniqueDevices = {};

      for (var r in results) {
        uniqueDevices[r.device.remoteId.toString()] = r;
      }

      setState(() {
        scanResults = uniqueDevices.values.toList();
      });

    });

    await Future.delayed(const Duration(seconds: 6));

    await FlutterBluePlus.stopScan();

    setState(() {
      isScanning = false;
    });

  }

  // ---------------- CONNECT DEVICE ----------------

  Future<void> connectDevice(BluetoothDevice device) async {

    try {

      await device.connect(timeout: const Duration(seconds: 10));

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("saved_device", device.remoteId.toString());

      setState(() {
        pairedDeviceId = device.remoteId.toString();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DeviceControlPage(device: device),
        ),
      );

    } catch (e) {

      print("Connection Error: $e");

    }

  }

  // ---------------- CONNECT SAVED DEVICE ----------------

  void connectSavedDevice() {

    FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

    FlutterBluePlus.scanResults.listen((results) {

      for (ScanResult r in results) {

        if (r.device.remoteId.toString() == pairedDeviceId) {

          FlutterBluePlus.stopScan();

          connectDevice(r.device);

          break;

        }

      }

    });

  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("BLE Device Manager"),
        backgroundColor: Colors.blue,
      ),

      body: Column(

        children: [

          const SizedBox(height: 15),

          ElevatedButton(
            onPressed: startScan,
            child: Text(isScanning ? "Scanning..." : "Scan Devices"),
          ),

          const SizedBox(height: 20),

          // -------- PAIRED DEVICE --------

          if (pairedDeviceId != null)
            Column(
              children: [

                const Text(
                  "Paired Device",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),

                ListTile(

                  leading: const Icon(Icons.bluetooth_connected),

                  title: const Text("Saved Device"),

                  subtitle: Text(pairedDeviceId!),

                  onTap: connectSavedDevice,

                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: clearPairedDevice,
                  ),

                ),

                const Divider(),

              ],
            ),

          const Text(
            "Available Devices",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),

          Expanded(

            child: ListView.builder(

              itemCount: scanResults.length,

              itemBuilder: (context, index) {

                final result = scanResults[index];
                final device = result.device;

                return ListTile(

                  leading: const Icon(Icons.bluetooth),

                  title: Text(
                    device.platformName.isEmpty
                        ? "Unknown Device"
                        : device.platformName,
                  ),

                  subtitle: Text(device.remoteId.toString()),

                  trailing: ElevatedButton(

                    child: const Text("Pair"),

                    onPressed: () {
                      connectDevice(device);
                    },

                  ),

                );

              },

            ),

          ),

        ],

      ),

    );

  }

}