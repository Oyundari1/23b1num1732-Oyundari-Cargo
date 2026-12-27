import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../screens/admin_home_screen.dart';
import '../screens/customer_home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';

import '../screens/cargo_detail_screen.dart';
import '../screens/cargo_form_screen.dart';

import '../screens/admin_cargo_screen.dart';

String? redirectFor({
  required bool isRestoring,
  required AppUser? user,
  required String path,
}) {
  if (isRestoring) return path == '/splash' ? null : '/splash';

  final isPublic = path == '/login' || path == '/register';
  if (user == null) return isPublic ? null : '/login';

  final home = user.isAdmin ? '/admin' : '/home';
  if (isPublic || path == '/splash') return home;

  // Админы зам зөвхөн админд, бусад зам зөвхөн хэрэглэгчид
  final isAdminPath = path == '/admin' || path.startsWith('/admin/');
  return isAdminPath == user.isAdmin ? null : home;
}

GoRouter createRouter(AuthProvider auth) => GoRouter(
  initialLocation: '/splash',
  refreshListenable: auth, // нэвтрэх, гарах бүрт дахин шалгана
  redirect: (context, state) => redirectFor(
    isRestoring: auth.isRestoring,
    user: auth.user,
    path: state.uri.path,
  ),
  routes: [
    GoRoute(
      path: '/splash',
      builder: (_, _) =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
    GoRoute(path: '/home', builder: (_, _) => const CustomerHomeScreen()),
    GoRoute(path: '/home/add', builder: (_, _) => const CargoFormScreen()),
    GoRoute(
      path: '/home/cargo/:id',
      builder: (_, state) => CargoDetailScreen(cargoId: _idOf(state)),
    ),
    GoRoute(
      path: '/home/cargo/:id/edit',
      builder: (_, state) => CargoFormScreen(cargoId: _idOf(state)),
    ),
    GoRoute(path: '/admin', builder: (_, _) => const AdminHomeScreen()),
    GoRoute(
      path: '/admin/cargo/:id',
      builder: (_, state) => AdminCargoScreen(cargoId: _idOf(state)),
    ),
  ],
);

int _idOf(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
