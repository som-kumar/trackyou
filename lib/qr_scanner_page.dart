import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_core/firebase_core.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {

  bool scanned = false;

  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  final FirebaseDatabase db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    "https://trackyou-8dcb2-default-rtdb.asia-southeast1.firebasedatabase.app",
  );

  // ---------------- SEND FINDER LOCATION ----------------

  Future<void> sendFinderLocation(String deviceId) async {

    try {

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        print("Location service disabled");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        print("Location permanently denied");
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 10),
      );

      print("Finder location: ${pos.latitude}, ${pos.longitude}");

      await db.ref("found_reports/$deviceId").set({

        "lat": pos.latitude,
        "lng": pos.longitude,
        "time": DateTime.now().toString()

      });

      print("Location sent to Firebase");

    } catch (e) {

      print("Location error: $e");

    }

  }

  // ---------------- HANDLE QR ----------------

  void handleScan(String code) async {

    if (scanned) return;

    scanned = true;

    try {

      if (!code.startsWith("trackyou://secure/")) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid TrackYou QR")),
        );

        scanned = false;
        return;

      }

      List<String> parts = code.split("/");

      if (parts.length < 5) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("QR format error")),
        );

        scanned = false;
        return;

      }

      String deviceId = parts[3];
      String token = parts[4];

      if (token != "8f39a2") {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("QR Security Failed")),
        );

        scanned = false;
        return;

      }

      await sendFinderLocation(deviceId);

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location sent to owner")),
        );

        Navigator.pop(context);

      }

    } catch (e) {

      print("Scan error: $e");
      scanned = false;

    }

  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Scan TrackYou QR"),
        actions: [

          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () {
              controller.toggleTorch();
            },
          ),

        ],
      ),

      body: Stack(

        children: [

          MobileScanner(

            controller: controller,

            onDetect: (capture) {

              for (final barcode in capture.barcodes) {

                final String? code = barcode.rawValue;

                if (code != null && code.isNotEmpty) {
                  handleScan(code);
                }

              }

            },

          ),

          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.red,
                  width: 4,
                ),
              ),
            ),
          ),

        ],

      ),

    );

  }

}