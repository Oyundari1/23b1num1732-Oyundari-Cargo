import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/local/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  runApp(CargoApp(database: database, sessionStorage: SecureSessionStorage()));
}
