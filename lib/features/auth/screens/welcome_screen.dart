import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Image(image: AssetImage('assets/branding/logo.png'), width: 88, height: 88),
                  const SizedBox(height: 16),
                  const Text(
                    'Swasti Health',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.brandDark),
                  ),
                  const SizedBox(height: 4),
                  const Text('Book a service or sign in', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 32),
                  _RoleCard(
                    icon: Icons.biotech,
                    title: 'Book a Test',
                    subtitle: 'Lab tests with home sample collection',
                    onTap: () => context.push('/book-test'),
                  ),
                  const SizedBox(height: 14),
                  _RoleCard(
                    icon: Icons.event_available,
                    title: 'Book a Doctor',
                    subtitle: 'Consult online or at the clinic',
                    onTap: () => context.push('/book-doctor'),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 10),
                  _RoleCard(
                    icon: Icons.medical_services,
                    title: 'Doctor Login',
                    subtitle: 'Consultations, prescriptions & schedule',
                    onTap: () => context.push('/login?role=doctor'),
                  ),
                  const SizedBox(height: 14),
                  _RoleCard(
                    icon: Icons.healing,
                    title: 'Nurse Login',
                    subtitle: 'Home visits & patient care',
                    onTap: () => context.push('/login?role=nurse'),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => context.push('/login?role=admin'),
                    child: const Text('Staff / Admin login'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/track-order'),
                    child: const Text('Track an existing order'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.brand.withOpacity(0.12),
                child: Icon(icon, color: AppColors.brand),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
