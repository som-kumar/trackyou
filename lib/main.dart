import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'notification_service.dart';

import 'home_page.dart';
import 'login_page.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Firebase Realtime Database with correct region
  FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    "https://trackyou-8dcb2-default-rtdb.asia-southeast1.firebasedatabase.app",
  );

  // Initialize local notifications
  await NotificationService.init();

  runApp(const TrackYouApp());
}

class TrackYouApp extends StatelessWidget {
  const TrackYouApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "TrackYou",

      home: FirebaseAuth.instance.currentUser == null
          ? const LoginPage()
          : const HomePage(),
    );

  }
}