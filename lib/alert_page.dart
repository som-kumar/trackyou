import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_database/firebase_database.dart';

import 'map_screen.dart';
import 'home_page.dart';

class AlertPage extends StatefulWidget {
  const AlertPage({super.key});

  @override
  State<AlertPage> createState() => _AlertPageState();
}

class _AlertPageState extends State<AlertPage> {

  final AudioPlayer player = AudioPlayer();
  bool alarmPlaying = false;

  @override
  void initState() {
    super.initState();
    startAlarm();
  }

  // ---------- START ALARM ----------

  Future<void> startAlarm() async {

    if (alarmPlaying) return;

    try {

      await player.setReleaseMode(ReleaseMode.loop);

      await player.play(
        AssetSource('sounds/alarm.mp3'),
        volume: 1.0,
      );

      alarmPlaying = true;

    } catch (e) {
      print("Alarm start error: $e");
    }

  }

  // ---------- STOP ALARM ----------

  Future<void> stopAlarm() async {

    try {
      await player.stop();
      alarmPlaying = false;
    } catch (e) {
      print("Alarm stop error: $e");
    }

  }

  // ---------- LIVE TRACK ----------

  Future<void> openLiveTrack() async {

    await stopAlarm();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const MapScreen(),
      ),
    );

  }

  // ---------- CLOSE ALARM ----------

  Future<void> closeAlarm() async {

    await stopAlarm();

    // Clear finder report so alert doesn't repeat
    await FirebaseDatabase.instance
        .ref("found_reports/device001")
        .remove();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const HomePage(),
      ),
          (route) => false,
    );

  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.red,

      body: Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Icon(
              Icons.warning,
              color: Colors.white,
              size: 100,
            ),

            const SizedBox(height: 20),

            const Text(
              "DEVICE ALERT",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Your device is out of range or has been found.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 40),

            // -------- LIVE TRACK BUTTON --------

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15),
              ),

              onPressed: openLiveTrack,

              child: const Text(
                "Live Track",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),

            ),

            const SizedBox(height: 20),

            // -------- CLOSE ALARM BUTTON --------

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15),
              ),

              onPressed: closeAlarm,

              child: const Text(
                "Close Alarm",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),

            ),

          ],

        ),

      ),

    );

  }

}