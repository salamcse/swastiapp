import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../core/providers.dart';
import '../../core/roles.dart';
import '../../models/user.dart';
import '../doctor/screens/doctor_portal_screen.dart';

class _Tile {
  final String title;
  final IconData icon;
  final String route;
  final Color color;
  const _Tile(this.title, this.icon, this.route, {this.color = AppColors.brand});
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    // Mirror web /dashboard redirect: doctors land directly in the Doctor Portal.
    if (user.isDoctor && !user.isAdminStaff) {
      return const DoctorPortalScreen(isRootHome: true);
    }

    final tiles = _tilesFor(user);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Swasti Health'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: AppColors.tealDark,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, ${user.name}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.sidebarForeground),
                ),
                Text(
                  user.roles.map((r) => Roles.labels[r] ?? r).join(', '),
                  style: const TextStyle(color: AppColors.sidebarForeground, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: tiles.isEmpty
                ? const Center(child: Text('No modules available for your role yet.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: tiles.length,
                    itemBuilder: (context, index) {
                      final tile = tiles[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push(tile.route),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(tile.icon, size: 32, color: tile.color),
                                const SizedBox(height: 10),
                                Text(
                                  tile.title,
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.brandDark),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<_Tile> _tilesFor(User user) {
    final tiles = <_Tile>[];
    if (user.isDoctor || user.hasAnyRole([Roles.superAdmin])) {
      tiles.add(const _Tile('Doctor Portal', Icons.medical_information, '/doctor', color: Color(0xFF1D6FA5)));
    }
    if (user.isProvider) {
      tiles.add(const _Tile('My Jobs', Icons.assignment_turned_in, '/assignments'));
    }
    if (Roles.any(user.roles, Roles.patients)) {
      tiles.add(const _Tile('Patients', Icons.people, '/patients'));
    }
    if (Roles.any(user.roles, Roles.bookings)) {
      tiles.add(const _Tile('Bookings', Icons.calendar_month, '/bookings'));
    }
    if (Roles.any(user.roles, Roles.pathology)) {
      tiles.add(const _Tile('Pathology', Icons.biotech, '/pathology'));
    }
    if (Roles.any(user.roles, Roles.radiology)) {
      tiles.add(const _Tile('Radiology', Icons.medical_information, '/radiology'));
    }
    if (Roles.any(user.roles, Roles.nursing)) {
      tiles.add(const _Tile('Nursing', Icons.healing, '/nursing'));
    }
    if (Roles.any(user.roles, Roles.consultations)) {
      tiles.add(const _Tile('Consultations', Icons.video_call, '/consultations'));
    }
    if (Roles.any(user.roles, Roles.providers)) {
      tiles.add(const _Tile('Providers', Icons.badge, '/providers'));
    }
    if (Roles.any(user.roles, Roles.finance)) {
      tiles.add(const _Tile('Invoices', Icons.receipt_long, '/finance/invoices', color: AppColors.teal));
      tiles.add(const _Tile('Payments', Icons.payments, '/finance/payments', color: AppColors.teal));
      tiles.add(const _Tile('Expenses', Icons.money_off, '/finance/expenses', color: AppColors.teal));
      tiles.add(const _Tile('Commissions', Icons.percent, '/finance/commissions', color: AppColors.teal));
      tiles.add(const _Tile('Payouts', Icons.account_balance_wallet, '/finance/payouts', color: AppColors.teal));
      tiles.add(const _Tile('Finance Reports', Icons.bar_chart, '/finance/reports', color: AppColors.teal));
    }
    return tiles;
  }
}
