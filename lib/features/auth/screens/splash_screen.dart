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
            Icon(Icons.local_hospital, size: 56, color: AppColors.brand),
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
