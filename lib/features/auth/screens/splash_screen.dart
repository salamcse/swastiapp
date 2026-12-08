import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image(image: AssetImage('assets/branding/logo.png'), width: 72, height: 72),
            SizedBox(height: 16),
            Text(
              'Swasti Health',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.brandDark),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: AppColors.brand),
          ],
        ),
      ),
    );
  }
}
