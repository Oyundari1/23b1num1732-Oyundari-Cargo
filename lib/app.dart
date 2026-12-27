import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'core/router.dart';
import 'data/firebase/cloud_repository.dart';
import 'data/local/cargo_dao.dart';
import 'data/local/session_storage.dart';
import 'data/local/user_dao.dart';
import 'providers/admin_cargo_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cargo_provider.dart';

import 'core/theme.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.database,
    required this.sessionStorage,
    this.cloud,
  });

  final Database database;
  final SessionStorage sessionStorage;
  final CloudRepository? cloud; // Firebase-гүй үед null

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final AuthProvider _auth;
  late final CargoProvider _cargos;
  late final AdminCargoProvider _admin;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final cargoDao = CargoDao(widget.database);
    _cargos = CargoProvider(cargoDao, widget.cloud);
    _admin = AdminCargoProvider(cargoDao, widget.cloud);
    _auth =
        AuthProvider(
            UserDao(widget.database),
            widget.sessionStorage,
            widget.cloud,
          )
          ..addListener(_syncUser)
          ..restore();
    _router = createRouter(_auth); // build() дотор биш, нэг удаа
  }

  // Нэвтрэх, гарах бүрт жагсаалтуудыг тухайн хүнд холбоно
  void _syncUser() {
    _cargos.bind(_auth.user);
    _admin.bind(_auth.user);
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    _cargos.dispose();
    _admin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: _auth),
      ChangeNotifierProvider.value(value: _cargos),
      ChangeNotifierProvider.value(value: _admin),
    ],
    child: MaterialApp.router(
      title: 'Карго',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    ),
  );
}
