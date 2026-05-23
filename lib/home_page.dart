import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'map_screen.dart';
import 'ble_scan_page.dart';
import 'qr_scanner_page.dart';
import 'finder_location_page.dart';
import 'alert_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  bool alertOpened = false;
  bool firstLoadFinder = true;
  bool firstLoadStatus = true;

  String deviceStatus = "Safe";

  @override
  void initState() {
    super.initState();
    listenForFinder();
    listenForDeviceStatus();
  }

  // ---------------- QR FINDER LISTENER ----------------

  void listenForFinder() {

    FirebaseDatabase.instance
        .ref("found_reports/device001")
        .onValue
        .listen((event) {

      if (firstLoadFinder) {
        firstLoadFinder = false;
        return;
      }

      if (event.snapshot.value != null && !alertOpened) {

        alertOpened = true;

        setState(() {
          deviceStatus = "Found";
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AlertPage(),
          ),
        );

        Future.delayed(const Duration(seconds: 5), () {
          alertOpened = false;
        });

      }

    });

  }

  // ---------------- BLE STATUS LISTENER ----------------

  void listenForDeviceStatus() {

    FirebaseDatabase.instance
        .ref("devices/device001/status")
        .onValue
        .listen((event) {

      if (event.snapshot.value == null) return;

      String status = event.snapshot.value.toString().toLowerCase().trim();

      if (firstLoadStatus) {
        firstLoadStatus = false;
        return;
      }

      setState(() {

        if (status == "safe") {
          deviceStatus = "Safe";
        } else if (status == "lost") {
          deviceStatus = "Lost";
        } else {
          deviceStatus = "Found";
        }

      });

      if (status == "lost" && !alertOpened) {

        alertOpened = true;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AlertPage(),
          ),
        );

        Future.delayed(const Duration(seconds: 5), () {
          alertOpened = false;
        });

      }

    });

  }

  // ---------------- STATUS COLOR ----------------

  Color statusColor() {

    switch (deviceStatus) {

      case "Safe":
        return Colors.green;

      case "Lost":
        return Colors.orange;

      case "Found":
        return Colors.red;

      default:
        return Colors.grey;

    }

  }

  // ---------------- LOGOUT ----------------

  Future<void> logout() async {

    await FirebaseAuth.instance.signOut();

    if (mounted) {

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
      );

    }

  }

  // ---------------- FEATURE CARD ----------------

  Widget featureCard(
      IconData icon,
      String title,
      String description,
      VoidCallback onTap
      ) {

    return Card(

      elevation: 6,

      margin: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 20
      ),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),

      child: ListTile(

        contentPadding: const EdgeInsets.all(15),

        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(icon, color: Colors.blue),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        subtitle: Text(description),

        trailing: const Icon(Icons.arrow_forward_ios),

        onTap: onTap,

      ),

    );

  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(

      appBar: AppBar(

        title: const Text("TrackYou"),

        backgroundColor: Colors.blue,

        actions: [

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )

        ],

      ),

      drawer: Drawer(

        child: ListView(

          children: [

            UserAccountsDrawerHeader(

              decoration: const BoxDecoration(
                color: Colors.blue,
              ),

              accountName: const Text("TrackYou User"),

              accountEmail: Text(
                user?.email ?? "No Email",
              ),

              currentAccountPicture: const CircleAvatar(
                backgroundImage: NetworkImage(
                  "https://i.pravatar.cc/150?img=12",
                ),
              ),

            ),

            ListTile(
              leading: const Icon(Icons.map),
              title: const Text("Live Tracking"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MapScreen(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.bluetooth),
              title: const Text("Scan BLE Device"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BleScanPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.qr_code_scanner),
              title: const Text("Scan TrackYou QR"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const QrScannerPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text("Finder Location"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FinderLocationPage(),
                  ),
                );
              },
            ),

          ],

        ),

      ),

      body: SingleChildScrollView(

        child: Column(

          children: [

            const SizedBox(height: 25),

            // -------- STATUS CARD --------

            Card(

              elevation: 8,

              margin: const EdgeInsets.symmetric(horizontal: 20),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              child: Padding(

                padding: const EdgeInsets.all(20),

                child: Column(

                  children: [

                    const Text(
                      "Device Status",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(

                      padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15
                      ),

                      decoration: BoxDecoration(
                        color: statusColor(),
                        borderRadius: BorderRadius.circular(30),
                      ),

                      child: Text(

                        deviceStatus,

                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),

                      ),

                    ),

                  ],

                ),

              ),

            ),

            const SizedBox(height: 30),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "TrackYou helps you monitor and recover your device using GPS tracking, Bluetooth protection, and QR recovery.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 25),

            featureCard(
              Icons.gps_fixed,
              "Live GPS Tracking",
              "Track your device location in real-time.",
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MapScreen(),
                  ),
                );
              },
            ),

            featureCard(
              Icons.bluetooth,
              "BLE Protection",
              "Connect your tracking device.",
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BleScanPage(),
                  ),
                );
              },
            ),

            featureCard(
              Icons.qr_code,
              "QR Recovery",
              "Finder can send location by scanning QR.",
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const QrScannerPage(),
                  ),
                );
              },
            ),

            featureCard(
              Icons.location_on,
              "Finder Location",
              "See location sent by finder.",
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FinderLocationPage(),
                  ),
                );
              },
            ),

            const SizedBox(height: 40),

          ],

        ),

      ),

    );

  }

}