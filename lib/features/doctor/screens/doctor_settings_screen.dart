import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../core/providers.dart';
import '../../../models/doctor_portal.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';

class DoctorSettingsScreen extends ConsumerStatefulWidget {
  final DoctorProfile? doctor;
  final DoctorAffiliateSummary? affiliateSummary;

  const DoctorSettingsScreen({super.key, this.doctor, this.affiliateSummary});

  @override
  ConsumerState<DoctorSettingsScreen> createState() => _DoctorSettingsScreenState();
}

class _DoctorSettingsScreenState extends ConsumerState<DoctorSettingsScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _savingProfile = false;
  bool _savingPassword = false;
  String? _profileError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _nameCtrl = TextEditingController(text: user?.name ?? widget.doctor?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? widget.doctor?.email ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    setState(() {
      _savingProfile = true;
      _profileError = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).updateProfile(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    } on ApiException catch (e) {
      setState(() => _profileError = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _savePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    setState(() {
      _savingPassword = true;
      _passwordError = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).updatePassword(
            currentPassword: _currentPasswordCtrl.text,
            password: _newPasswordCtrl.text,
            passwordConfirmation: _confirmPasswordCtrl.text,
          );
      _currentPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      _confirmPasswordCtrl.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully.')),
      );
    } on ApiException catch (e) {
      setState(() => _passwordError = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    final aff = widget.affiliateSummary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.tealDark,
        foregroundColor: Colors.white,
        title: const Text('Doctor Profile & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (doc != null) ...[
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.brand.withOpacity(0.14),
                          backgroundImage: doc.photoUrl != null ? NetworkImage(doc.photoUrl!) : null,
                          child: doc.photoUrl == null
                              ? Text(
                                  doctorInitials(doc.name),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brand),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(doc.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              if (doc.qualifications?.isNotEmpty == true)
                                Text(doc.qualifications!, style: const TextStyle(fontSize: 12)),
                              Text(
                                [doc.designation, doc.specialtyName].where((e) => e != null && e.isNotEmpty).join(' · '),
                                style: const TextStyle(fontSize: 12, color: AppColors.brand, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    if (doc.bmdcNumber?.isNotEmpty == true) _InfoRow('BM&DC Reg. No', doc.bmdcNumber!),
                    _InfoRow('Consultation Fee', '৳${doc.consultationFee}'),
                    if (doc.consultationMode?.isNotEmpty == true)
                      _InfoRow('Consultation Mode', doc.consultationMode!.toUpperCase()),
                    if (doc.currentHospital?.isNotEmpty == true) _InfoRow('Hospital / Chamber', doc.currentHospital!),
                    if (doc.serviceArea?.isNotEmpty == true) _InfoRow('Service Area', doc.serviceArea!),
                    _InfoRow('Visiting Hours', doc.visitingSummary),
                    if (doc.dayTimeSlots.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text('Weekly Schedule', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      const SizedBox(height: 4),
                      for (final entry in doc.dayTimeSlots.entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '${entry.key}: ${entry.value.map((s) => '${s['start']}–${s['end']}').join(', ')}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (aff != null && aff.affiliateCode.isNotEmpty) ...[
            Card(
              color: AppColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.brandLight),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.card_giftcard, color: AppColors.brand),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Referral ID: ${aff.affiliateCode}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.brandDark),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: aff.affiliateCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Affiliate ID ${aff.affiliateCode} copied!')),
                            );
                          },
                          icon: const Icon(Icons.copy, size: 15),
                          label: const Text('Copy'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Share with Doctors (৳${aff.doctorBonusAmount.toStringAsFixed(0)} bonus) or Nurses (৳${aff.nurseBonusAmount.toStringAsFixed(0)} bonus) during registration.',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Text('Approved: ${aff.approvedDoctors} Dr · ${aff.approvedNurses} Nurse',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        if (aff.pendingReferrals > 0)
                          Text('Pending: ${aff.pendingReferrals}',
                              style: const TextStyle(fontSize: 12, color: AppColors.gold, fontWeight: FontWeight.w600)),
                        Text('Earned: ৳${aff.totalEarned.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                        Text('Unpaid: ৳${aff.unpaidBalance.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Update Profile
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _profileFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Account Information', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (_profileError != null) ErrorBanner(_profileError!),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    LoadingButton(isLoading: _savingProfile, onPressed: _saveProfile, label: 'Update Profile'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Change Password
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _passwordFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Change Password', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (_passwordError != null) ErrorBanner(_passwordError!),
                    TextFormField(
                      controller: _currentPasswordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Current password', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _newPasswordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'New password', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmPasswordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Confirm new password', border: OutlineInputBorder()),
                      validator: (v) => v != _newPasswordCtrl.text ? 'Passwords do not match' : null,
                    ),
                    const SizedBox(height: 14),
                    LoadingButton(isLoading: _savingPassword, onPressed: _savePassword, label: 'Update Password'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              ref.read(authControllerProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
