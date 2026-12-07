import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../auth_controller.dart';

class TwoFactorScreen extends ConsumerStatefulWidget {
  const TwoFactorScreen({super.key});

  @override
  ConsumerState<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends ConsumerState<TwoFactorScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final isLoading = auth.status == AuthStatus.authenticating;

    return Scaffold(
      appBar: AppBar(title: const Text('Two-factor verification')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Enter the 6-digit code from your authenticator app, or a recovery code.'),
                const SizedBox(height: 16),
                if (auth.error != null) ErrorBanner(auth.error!),
                TextField(
                  controller: _codeController,
                  decoration: const InputDecoration(labelText: 'Code', border: OutlineInputBorder()),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 16),
                LoadingButton(
                  isLoading: isLoading,
                  label: 'Verify',
                  onPressed: () {
                    if (_codeController.text.trim().isEmpty) return;
                    ref.read(authControllerProvider.notifier).verifyTwoFactor(_codeController.text.trim());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
