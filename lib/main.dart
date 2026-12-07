import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'core/router.dart';

void main() {
  runApp(const ProviderScope(child: SwastiApp()));
}

class SwastiApp extends ConsumerWidget {
  const SwastiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Swasti Health',
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
