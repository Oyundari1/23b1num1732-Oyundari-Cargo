import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/auth_fields.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final error = await context.read<AuthProvider>().login(
      _phone.text,
      _password.text,
    );
    // Амжилттай бол router өөрөө нүүр рүү шилжүүлнэ.
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Нэвтрэх')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PhoneField(key: const Key('login-phone'), controller: _phone),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('login-password'),
              controller: _password,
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
              key: const Key('login-submit'),
              onPressed: isLoading ? null : _submit,
              child: Text(isLoading ? 'Түр хүлээнэ үү…' : 'Үргэлжлүүлэх'),
            ),
            TextButton(
              onPressed: () => context.go('/register'),
              child: const Text('Шинээр бүртгүүлэх'),
            ),
          ],
        ),
      ),
    );
  }
}
