import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../providers/auth_provider.dart';
import '../providers/cargo_provider.dart';
import '../widgets/message_view.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cargos = context.watch<CargoProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: [
          IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/home/add'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Нийт төлбөр'),
              subtitle: const Text('Олгогдоогүй ачаа'),
              trailing: Text(
                formatPrice(cargos.totalDue),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          Expanded(child: _buildList(context, cargos)),
        ],
      ),
    );
  }

  // 4 төлөв: ачаалж буй, алдаа, хоосон, өгөгдөлтэй.
  Widget _buildList(BuildContext context, CargoProvider cargos) {
    final items = cargos.items;
    final error = cargos.error;
    if (cargos.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return MessageView(
        icon: Icons.error_outline,
        message: error,
        onRetry: cargos.load,
      );
    }
    if (items.isEmpty) {
      return const MessageView(
        icon: Icons.inventory_2_outlined,
        message: 'Бүртгэлтэй ачаа алга',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final cargo = items[i];
        return ListTile(
          key: ValueKey(cargo.id),
          leading: const Icon(Icons.inventory_2_outlined),
          title: Text(cargo.trackCode),
          subtitle: Text(cargo.status.label),
          trailing: Text(formatPrice(cargo.price)),
          onTap: () => context.push('/home/cargo/${cargo.id}'),
        );
      },
    );
  }
}
