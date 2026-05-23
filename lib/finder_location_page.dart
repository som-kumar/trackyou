import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'notification_service.dart';

class FinderLocationPage extends StatefulWidget {
  const FinderLocationPage({super.key});

  @override
  State<FinderLocationPage> createState() => _FinderLocationPageState();
}

class _FinderLocationPageState extends State<FinderLocationPage> {

  LatLng? finderLocation;
  GoogleMapController? mapController;

  bool notificationSent = false;

  final FirebaseDatabase db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    "https://trackyou-8dcb2-default-rtdb.asia-southeast1.firebasedatabase.app",
  );

  @override
  void initState() {
    super.initState();
    listenFinderLocation();
  }

  // -------- LISTEN FINDER LOCATION --------

  void listenFinderLocation() {

    db.ref("found_reports/device001").onValue.listen((event) {

      if (event.snapshot.value == null) return;

      final data = Map<String, dynamic>.from(event.snapshot.value as Map);

      if (!data.containsKey("lat") || !data.containsKey("lng")) return;

      double lat = (data['lat'] as num).toDouble();
      double lng = (data['lng'] as num).toDouble();

      LatLng newLocation = LatLng(lat, lng);

      setState(() {
        finderLocation = newLocation;
      });

      // Move map camera
      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLng(newLocation),
        );
      }

      // Send notification only once per update
      if (!notificationSent) {

        NotificationService.showNotification(
          "Device Found!",
          "Someone scanned your TrackYou QR and sent location.",
        );

        notificationSent = true;
      }

    });

  }

  @override
  Widget build(BuildContext context) {

    if (finderLocation == null) {

      return const Scaffold(
        body: Center(
          child: Text(
            "Waiting for finder location...",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );

    }

    return Scaffold(

      appBar: AppBar(
        title: const Text("Finder Location"),
        backgroundColor: Colors.red,
      ),

      body: GoogleMap(

        initialCameraPosition: CameraPosition(
          target: finderLocation!,
          zoom: 16,
        ),

        onMapCreated: (controller) {
          mapController = controller;
        },

        markers: {

          Marker(
            markerId: const MarkerId("finder"),
            position: finderLocation!,
            infoWindow: const InfoWindow(
              title: "Device Found Here",
            ),
          )

        },

        zoomControlsEnabled: true,
        myLocationEnabled: true,

      ),

    );

  }

}