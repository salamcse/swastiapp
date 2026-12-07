import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Color-codes any of the backend's status/stage enum strings consistently
/// (green=completed/paid/verified family, red=rejected/cancelled, gold=pending).
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  static const _positive = {
    'completed', 'paid', 'accepted', 'confirmed', 'verified', 'approved', 'active',
    'available', 'delivered', 'report_delivered', 'report_verified',
  };
  static const _negative = {
    'rejected', 'cancelled', 'suspended', 'inactive', 'reversed', 'no_show', 'refunded',
  };

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    Color color;
    if (_positive.any(normalized.contains)) {
      color = Colors.green;
    } else if (_negative.any(normalized.contains)) {
      color = Colors.red;
    } else {
      color = AppColors.gold;
    }
    final label = status.replaceAll('_', ' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
