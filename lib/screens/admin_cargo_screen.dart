import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/validators.dart';
import '../providers/admin_cargo_provider.dart';
import '../providers/cargo_provider.dart' show CargoDetail;
import '../widgets/message_view.dart';
import '../widgets/status_timeline.dart';

class AdminCargoScreen extends StatefulWidget {
  const AdminCargoScreen({super.key, required this.cargoId});
  final int cargoId;

  @override
  State<AdminCargoScreen> createState() => _AdminCargoScreenState();
}

class _AdminCargoScreenState extends State<AdminCargoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  late Future<CargoDetail> _detail;
  bool _isBusy = false; // хоёр дарахад хоёр алхам явахаас хамгаална

  @override
  void initState() {
    super.initState();
    _detail = _load();
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<CargoDetail> _load() async {
    final detail = await context.read<AdminCargoProvider>().detail(
      widget.cargoId,
    );
    if (mounted) _weight.text = detail.cargo.weightKg?.toString() ?? '';
    return detail;
  }

  void _reload() {
    setState(() {
      _detail = _load();
    });
  }

  Future<void> _run(Future<String?> Function() action) async {
    setState(() => _isBusy = true);
    final error = await action();
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (error == null) {
      _reload();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _saveWeight() {
    if (!_formKey.currentState!.validate()) return;
    final weight = double.parse(_weight.text.trim().replaceAll(',', '.'));
    _run(
      () =>
          context.read<AdminCargoProvider>().setWeight(widget.cargoId, weight),
    );
  }

  void _advance() =>
      _run(() => context.read<AdminCargoProvider>().advance(widget.cargoId));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ачаа (Админ)')),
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
    final (:cargo, :history) = detail;
    final next = cargo.status.next;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(cargo.trackCode, style: Theme.of(context).textTheme.headlineSmall),
        Text(cargo.description),
        Text('${cargo.ownerName} · ${cargo.ownerPhone}'),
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
        if (cargo.status.canSetWeight)
          Form(
            key: _formKey,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Жин (кг)'),
                    validator: validateWeight,
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _isBusy ? null : _saveWeight,
                  child: const Text('Хадгалах'),
                ),
              ],
            ),
          ),
        const Divider(),
        StatusTimeline(history: history),
        if (next != null)
          FilledButton(
            onPressed: _isBusy ? null : _advance,
            child: Text('Дараагийн шат: ${next.label}'),
          ),
      ],
    );
  }
}
