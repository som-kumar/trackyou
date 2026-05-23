import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'alert_page.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  BluetoothDevice? targetDevice;

  bool isConnected = false;
  bool isConnecting = false;

  GoogleMapController? mapController;

  LatLng currentPosition = const LatLng(20.5937, 78.9629);

  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    autoConnectSavedDevice();
    listenLocation();
  }

  // ---------------- BLE AUTO CONNECT ----------------

  Future<void> autoConnectSavedDevice() async {

    final prefs = await SharedPreferences.getInstance();
    String? savedId = prefs.getString("saved_device");

    if (savedId == null) return;

    FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

    FlutterBluePlus.scanResults.listen((results) {

      for (ScanResult r in results) {

        if (r.device.remoteId.toString() == savedId) {

          targetDevice = r.device;

          FlutterBluePlus.stopScan();

          connectDevice();
          break;

        }

      }

    });

  }

  // ---------------- CONNECT DEVICE ----------------

  void connectDevice() async {

    if (targetDevice == null || isConnecting) return;

    isConnecting = true;

    try {

      await targetDevice!.connect(autoConnect: false);

      setState(() {
        isConnected = true;
      });

      await onDeviceConnected();

      targetDevice!.connectionState.listen((state) {

        if (state == BluetoothConnectionState.disconnected) {

          onDeviceDisconnected();

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const AlertPage(),
            ),
                (route) => false,
          );

        }

      });

    } catch (e) {

      isConnecting = false;

    }

  }

  // ---------------- FIRESTORE STATUS ----------------

  Future<void> onDeviceDisconnected() async {

    await FirebaseFirestore.instance
        .collection('devices')
        .doc('device001')
        .update({
      'status': 'lost',
      'lastUpdated': FieldValue.serverTimestamp(),
    });

  }

  Future<void> onDeviceConnected() async {

    await FirebaseFirestore.instance
        .collection('devices')
        .doc('device001')
        .update({
      'status': 'safe',
      'lastUpdated': FieldValue.serverTimestamp(),
    });

  }

  // ---------------- FIREBASE LOCATION LISTENER ----------------

  void listenLocation() {

    FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL:
      "https://trackyou-8dcb2-default-rtdb.asia-southeast1.firebasedatabase.app",
    )
        .ref('devices/device001')
        .onValue
        .listen((event) {

      final data = event.snapshot.value;

      if (data == null) return;

      final map = Map<String, dynamic>.from(data as Map);

      double lat = (map['lat'] as num).toDouble();
      double lng = (map['lng'] as num).toDouble();

      LatLng newPosition = LatLng(lat, lng);

      setState(() {

        currentPosition = newPosition;

        markers = {
          Marker(
            markerId: const MarkerId("device"),
            position: newPosition,
          )
        };

      });

      if (mapController != null) {

        mapController!.animateCamera(
          CameraUpdate.newLatLng(newPosition),
        );

      }

    });

  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("TrackYou Live Map"),
        backgroundColor: Colors.blue,
      ),

      body: GoogleMap(

        initialCameraPosition: CameraPosition(
          target: currentPosition,
          zoom: 16,
        ),

        markers: markers,

        myLocationEnabled: true,
        zoomControlsEnabled: true,

        onMapCreated: (controller) {
          mapController = controller;
        },

      ),

    );

  }

}