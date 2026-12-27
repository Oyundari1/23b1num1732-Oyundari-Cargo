import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/local/session_storage.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase холбогдлоо');
  } catch (e) {
    debugPrint('Firebase идэвхгүй: $e'); // апп SQLite-ээр ажиллана
  }
  runApp(CargoApp(database: database, sessionStorage: SecureSessionStorage()));
}
