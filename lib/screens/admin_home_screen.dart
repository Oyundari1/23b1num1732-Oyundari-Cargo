import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/cargo_status.dart';
import '../providers/admin_cargo_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/message_view.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cargos = context.watch<AdminCargoProvider>();
    return Scaffold(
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: cargos.setQuery,
              decoration: const InputDecoration(
                hintText: 'Трак код эсвэл утас',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _chip(cargos, null, 'Бүгд (${cargos.totalCount})'),
                for (final s in CargoStatus.values)
                  _chip(cargos, s, '${s.label} (${cargos.countOf(s)})'),
              ],
            ),
          ),
          Expanded(child: _buildList(cargos)),
        ],
      ),
    );
  }

  Widget _chip(AdminCargoProvider cargos, CargoStatus? status, String label) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(
          label: Text(label),
          selected: cargos.status == status,
          onSelected: (_) => cargos.setStatus(status),
        ),
      );

  // 4 төлөв: ачаалж буй, алдаа, хоосон, өгөгдөлтэй
  Widget _buildList(AdminCargoProvider cargos) {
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
        icon: Icons.search_off,
        message: 'Ачаа олдсонгүй',
      );
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final cargo = items[i];
        return ListTile(
          key: ValueKey(cargo.id),
          isThreeLine: true,
          title: Text(cargo.trackCode),
          subtitle: Text(
            '${cargo.ownerName} · ${cargo.ownerPhone}\n${cargo.status.label}',
          ),
          trailing: Text(formatPrice(cargo.price)),
          onTap: () => context.push('/admin/cargo/${cargo.id}'),
        );
      },
    );
  }
}
