import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Бүх ачаа (Админ)'),
      actions: [
        IconButton(
          tooltip: 'Гарах',
          icon: const Icon(Icons.logout),
          onPressed: () => context.read<AuthProvider>().logout(),
        ),
      ],
    ),
    body: const Center(child: Text('Админы нүүр')),
  );
}
