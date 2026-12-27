import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/firebase/cloud_repository.dart';
import 'data/local/app_database.dart';
import 'data/local/session_storage.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  CloudRepository? cloud;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    cloud = CloudRepository(FirebaseAuth.instance, FirebaseFirestore.instance);
    debugPrint('Firebase холбогдлоо');
  } catch (e) {
    debugPrint('Firebase идэвхгүй: $e'); // апп SQLite-ээр ажиллана
  }
  runApp(
    CargoApp(
      database: database,
      sessionStorage: SecureSessionStorage(),
      cloud: cloud,
    ),
  );
}
