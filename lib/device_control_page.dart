import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_database/firebase_database.dart';

class DeviceControlPage extends StatefulWidget {

  final BluetoothDevice device;

  const DeviceControlPage({super.key, required this.device});

  @override
  State<DeviceControlPage> createState() => _DeviceControlPageState();
}

class _DeviceControlPageState extends State<DeviceControlPage> {

  bool isConnected = true;

  @override
  void initState() {
    super.initState();

    widget.device.connectionState.listen((state) async {

      if (state == BluetoothConnectionState.connected) {

        setState(() {
          isConnected = true;
        });

        // UPDATE FIREBASE → SAFE
        await FirebaseDatabase.instance
            .ref("devices/device001/status")
            .set("safe");

      }

      if (state == BluetoothConnectionState.disconnected) {

        setState(() {
          isConnected = false;
        });

        // UPDATE FIREBASE → LOST
        await FirebaseDatabase.instance
            .ref("devices/device001/status")
            .set("lost");

      }

    });
  }

  // ---------- DISCONNECT BUTTON ----------

  Future<void> disconnectDevice() async {

    try {

      await widget.device.disconnect();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("saved_device");

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Device disconnected")),
        );

        Navigator.pop(context);

      }

    } catch (e) {

      print("Disconnect Error: $e");

    }

  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Device Control"),
        backgroundColor: Colors.blue,
      ),

      body: Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Icon(
              Icons.bluetooth_connected,
              size: 80,
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            Text(
              widget.device.platformName.isEmpty
                  ? "Connected Device"
                  : widget.device.platformName,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold
              ),
            ),

            const SizedBox(height: 10),

            Text(
              isConnected ? "Status: Connected" : "Status: Disconnected",
              style: TextStyle(
                fontSize: 18,
                color: isConnected ? Colors.green : Colors.red,
              ),
            ),

            const SizedBox(height: 40),

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15
                ),
              ),

              onPressed: disconnectDevice,

              child: const Text(
                "Disconnect Device",
                style: TextStyle(fontSize: 18),
              ),

            )

          ],

        ),

      ),

    );
  }
}