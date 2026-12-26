import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/cargo_provider.dart';

class CargoFormScreen extends StatefulWidget {
  const CargoFormScreen({super.key, this.cargoId});

  // null бол шинэ ачаа, үгүй бол засах
  final int? cargoId;

  @override
  State<CargoFormScreen> createState() => _CargoFormScreenState();
}

class _CargoFormScreenState extends State<CargoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _trackCode;
  late final TextEditingController _description;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final id = widget.cargoId;
    final cargo = id == null ? null : context.read<CargoProvider>().byId(id);
    _trackCode = TextEditingController(text: cargo?.trackCode);
    _description = TextEditingController(text: cargo?.description);
  }

  @override
  void dispose() {
    _trackCode.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final cargos = context.read<CargoProvider>();
    final id = widget.cargoId;
    final error = id == null
        ? await cargos.add(_trackCode.text, _description.text)
        : await cargos.update(id, _trackCode.text, _description.text);
    if (!mounted) return;
    if (error == null) {
      context.pop();
    } else {
      setState(() {
        _isSaving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.cargoId == null ? 'Ачаа нэмэх' : 'Ачаа засах'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _trackCode,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Трак код',
              hintText: 'YT1234567890',
            ),
            validator: validateTrackCode,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
            validator: validateDescription,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSaving ? null : _submit,
            child: const Text('Хадгалах'),
          ),
        ],
      ),
    ),
  );
}
