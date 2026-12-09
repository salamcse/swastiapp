import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../auth_controller.dart';

/// Which of the three entry points on [WelcomeScreen] brought the user here.
/// Admin/staff credentials are managed by HR/IT so there's no self-service
/// forgot-password or registration for that role — only doctors and nurses
/// get those.
enum LoginRole { admin, doctor, nurse }

class LoginScreen extends ConsumerStatefulWidget {
  final LoginRole role;
  const LoginScreen({super.key, required this.role});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).login(_emailController.text.trim(), _passwordController.text);
  }

  String get _title {
    switch (widget.role) {
      case LoginRole.admin:
        return 'Staff / Admin Login';
      case LoginRole.doctor:
        return 'Doctor Login';
      case LoginRole.nurse:
        return 'Nurse Login';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final isLoading = auth.status == AuthStatus.authenticating;
    final showSelfService = widget.role != LoginRole.admin;

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Image(image: AssetImage('assets/branding/logo.png'), width: 64, height: 64),
                    const SizedBox(height: 12),
                    Text(_title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    if (auth.error != null) ErrorBanner(auth.error!),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.isEmpty) ? 'Email is required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 8),
                    if (showSelfService)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => context.push('/forgot-password'),
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    const SizedBox(height: 8),
                    LoadingButton(isLoading: isLoading, onPressed: _submit, label: 'Log in'),
                    if (widget.role == LoginRole.doctor) ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Not registered yet?"),
                          TextButton(
                            onPressed: () => context.push('/doctor-register'),
                            child: const Text('Register as a doctor'),
                          ),
                        ],
                      ),
                    ],
                    if (widget.role == LoginRole.nurse) ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Not registered yet?"),
                          TextButton(
                            onPressed: () => context.push('/nurse-register'),
                            child: const Text('Register as a nurse'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
