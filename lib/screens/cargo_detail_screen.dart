import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/cargo_status.dart';
import '../providers/cargo_provider.dart';
import '../widgets/message_view.dart';

class CargoDetailScreen extends StatefulWidget {
  const CargoDetailScreen({super.key, required this.cargoId});
  final int cargoId;

  @override
  State<CargoDetailScreen> createState() => _CargoDetailScreenState();
}

class _CargoDetailScreenState extends State<CargoDetailScreen> {
  late Future<CargoDetail> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _load();
  }

  Future<CargoDetail> _load() =>
      context.read<CargoProvider>().detail(widget.cargoId);

  void _reload() {
    setState(() {
      _detail = _load();
    });
  }

  Future<void> _edit() async {
    await context.push('/home/cargo/${widget.cargoId}/edit');
    if (mounted) _reload();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ачааг устгах уу?'),
        content: const Text('Устгасан ачааг сэргээх боломжгүй.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final error = await context.read<CargoProvider>().delete(widget.cargoId);
    if (!mounted) return;
    if (error == null) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Дэлгэрэнгүй')),
    body: FutureBuilder<CargoDetail>(
      future: _detail,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return MessageView(
            icon: Icons.error_outline,
            message: '${snapshot.error}',
            onRetry: _reload,
          );
        }
        return _buildDetail(snapshot.requireData);
      },
    ),
  );

  Widget _buildDetail(CargoDetail detail) {
    final (:cargo, :history) = detail; // record задлах
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(cargo.trackCode, style: Theme.of(context).textTheme.headlineSmall),
        Text(cargo.description),
        const SizedBox(height: 16),
        ListTile(
          title: const Text('Жин'),
          trailing: Text(
            cargo.weightKg == null ? 'Жинлээгүй' : '${cargo.weightKg} кг',
          ),
        ),
        ListTile(
          title: const Text('Үнэ'),
          trailing: Text(formatPrice(cargo.price)),
        ),
        const Divider(),
        for (final status in CargoStatus.values)
          _buildStatusRow(
            status,
            history.where((e) => e.status == status).firstOrNull?.createdAt,
          ),
        if (cargo.status.canEdit) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit),
            label: const Text('Засах'),
          ),
          OutlinedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Устгах'),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusRow(CargoStatus status, DateTime? date) => ListTile(
    dense: true,
    leading: Icon(
      date == null ? Icons.radio_button_unchecked : Icons.check_circle,
    ),
    title: Text(status.label),
    trailing: Text(date == null ? '—' : formatDate(date)),
  );
}
