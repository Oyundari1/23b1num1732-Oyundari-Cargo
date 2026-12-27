import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../providers/cargo_provider.dart';
import '../widgets/message_view.dart';
import '../widgets/status_timeline.dart';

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
    _detail = _load(); // build() дотор биш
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
        StatusTimeline(history: history),
        if (cargo.status.canEdit) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit),
            label: const Text('Засах'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Устгах'),
          ),
        ],
      ],
    );
  }
}
