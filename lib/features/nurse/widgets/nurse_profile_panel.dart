import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../models/doctor_portal.dart' show KycFileItem;
import '../../../models/nurse_portal.dart';
import '../../../widgets/document_picker_field.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../nurse_portal_repository.dart';

const _kDays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

/// Nurse Profile panel — view/edit of the Provider record backing the nurse
/// account, mirroring DoctorProfilePanel's structure (hero header, view mode
/// with clinical/payout/KYC cards, edit mode form) minus the doctor-only
/// schedule/consultation fields that don't apply to nurses.
class NurseProfilePanel extends ConsumerStatefulWidget {
  final NurseProfile nurse;
  final Future<void> Function() onProfileSaved;

  const NurseProfilePanel({super.key, required this.nurse, required this.onProfileSaved});

  @override
  ConsumerState<NurseProfilePanel> createState() => _NurseProfilePanelState();
}

class _NurseProfilePanelState extends ConsumerState<NurseProfilePanel> {
  final _formKey = GlobalKey<FormState>();
  bool _editing = false;
  bool _saving = false;
  String? _error;

  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _qualificationCtrl;
  late TextEditingController _registrationNumberCtrl;
  late TextEditingController _experienceCtrl;
  late TextEditingController _specialtiesCtrl;
  late TextEditingController _serviceAreaCtrl;
  late TextEditingController _hospitalCtrl;
  late TextEditingController _bioCtrl;
  late TextEditingController _emergencyContactCtrl;
  late TextEditingController _nidCtrl;
  late TextEditingController _bkashCtrl;
  late TextEditingController _bankNameCtrl;
  late TextEditingController _bankAccNameCtrl;
  late TextEditingController _bankAccNumCtrl;
  late TextEditingController _bankBranchCtrl;

  String _payoutMethod = 'bkash';
  List<String> _availableDays = [];

  File? _photo;
  File? _cvFile;
  File? _nidFront;
  File? _nidBack;
  List<File> _eduCerts = [];
  List<File> _trnCerts = [];

  @override
  void initState() {
    super.initState();
    _initControllers(widget.nurse);
  }

  @override
  void didUpdateWidget(covariant NurseProfilePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.nurse != widget.nurse) {
      _syncFromNurse(widget.nurse);
    }
  }

  void _initControllers(NurseProfile n) {
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _qualificationCtrl = TextEditingController();
    _registrationNumberCtrl = TextEditingController();
    _experienceCtrl = TextEditingController();
    _specialtiesCtrl = TextEditingController();
    _serviceAreaCtrl = TextEditingController();
    _hospitalCtrl = TextEditingController();
    _bioCtrl = TextEditingController();
    _emergencyContactCtrl = TextEditingController();
    _nidCtrl = TextEditingController();
    _bkashCtrl = TextEditingController();
    _bankNameCtrl = TextEditingController();
    _bankAccNameCtrl = TextEditingController();
    _bankAccNumCtrl = TextEditingController();
    _bankBranchCtrl = TextEditingController();
    _syncFromNurse(n);
  }

  void _syncFromNurse(NurseProfile n) {
    _nameCtrl.text = n.name;
    _phoneCtrl.text = n.phone ?? '';
    _qualificationCtrl.text = n.qualification ?? '';
    _registrationNumberCtrl.text = n.registrationNumber ?? '';
    _experienceCtrl.text = n.experienceYears?.toString() ?? '';
    _specialtiesCtrl.text = n.nursingSpecialties.join(', ');
    _serviceAreaCtrl.text = n.serviceArea ?? '';
    _hospitalCtrl.text = n.currentHospital ?? '';
    _bioCtrl.text = n.bio ?? '';
    _emergencyContactCtrl.text = n.emergencyContact ?? '';
    _nidCtrl.text = n.nidNumber ?? '';
    _bkashCtrl.text = n.bkashNumber ?? '';
    _bankNameCtrl.text = n.bankName ?? '';
    _bankAccNameCtrl.text = n.bankAccountName ?? '';
    _bankAccNumCtrl.text = n.bankAccountNumber ?? '';
    _bankBranchCtrl.text = n.bankBranch ?? '';
    _payoutMethod = n.payoutMethod == 'bank' ? 'bank' : 'bkash';
    _availableDays = n.availableDays.isNotEmpty ? List<String>.from(n.availableDays) : List<String>.from(_kDays);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _qualificationCtrl.dispose();
    _registrationNumberCtrl.dispose();
    _experienceCtrl.dispose();
    _specialtiesCtrl.dispose();
    _serviceAreaCtrl.dispose();
    _hospitalCtrl.dispose();
    _bioCtrl.dispose();
    _emergencyContactCtrl.dispose();
    _nidCtrl.dispose();
    _bkashCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAccNameCtrl.dispose();
    _bankAccNumCtrl.dispose();
    _bankBranchCtrl.dispose();
    super.dispose();
  }

  void _toggleDay(String day) {
    setState(() {
      if (_availableDays.contains(day)) {
        _availableDays.remove(day);
      } else {
        _availableDays = _kDays.where((d) => _availableDays.contains(d) || d == day).toList();
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final fields = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'qualification': _qualificationCtrl.text.trim(),
        'registration_number': _registrationNumberCtrl.text.trim(),
        if (_experienceCtrl.text.trim().isNotEmpty) 'experience_years': int.tryParse(_experienceCtrl.text.trim()) ?? 0,
        'nursing_specialties': _specialtiesCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'service_area': _serviceAreaCtrl.text.trim(),
        'current_hospital': _hospitalCtrl.text.trim(),
        'available_days': _availableDays,
        'bio': _bioCtrl.text.trim(),
        if (_emergencyContactCtrl.text.trim().isNotEmpty) 'emergency_contact': _emergencyContactCtrl.text.trim(),
        'nid_number': _nidCtrl.text.trim(),
        'payout_method': _payoutMethod,
        if (_payoutMethod == 'bkash') 'bkash_number': _bkashCtrl.text.trim(),
        if (_payoutMethod == 'bank') ...{
          'bank_name': _bankNameCtrl.text.trim(),
          'bank_account_name': _bankAccNameCtrl.text.trim(),
          'bank_account_number': _bankAccNumCtrl.text.trim(),
          'bank_branch': _bankBranchCtrl.text.trim(),
        },
      };

      final res = await ref.read(nursePortalRepositoryProvider).updateProfile(
            fields,
            photo: _photo,
            cvFile: _cvFile,
            nidFront: _nidFront,
            nidBack: _nidBack,
            educationalCertificates: _eduCerts,
            trainingCertificates: _trnCerts,
          );

      if (!mounted) return;
      setState(() {
        _editing = false;
        _photo = null;
        _cvFile = null;
        _nidFront = null;
        _nidBack = null;
        _eduCerts = [];
        _trnCerts = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
      await widget.onProfileSaved();
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _previewFile(KycFileItem file, String badge) {
    showDialog(
      context: context,
      builder: (ctx) => _OwnFilePreviewDialog(
        file: file,
        badge: badge,
        loader: () => ref.read(nursePortalRepositoryProvider).fetchOwnFileBytes(file.fileId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nurse = widget.nurse;
    final kyc = nurse.kycDocuments;
    final totalDocs = kyc?.totalCount ?? 0;

    return RefreshIndicator(
      onRefresh: widget.onProfileSaved,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 6,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.tealDark, AppColors.brand]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: AppColors.brand.withOpacity(0.14),
                            backgroundImage: _photo != null
                                ? FileImage(_photo!) as ImageProvider
                                : (nurse.photoUrl != null ? NetworkImage(nurse.photoUrl!) : null),
                            child: (_photo == null && nurse.photoUrl == null)
                                ? Text(
                                    nurseInitials(nurse.name),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.brand),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(nurse.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (nurse.referralCode?.isNotEmpty == true)
                                      InkWell(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: nurse.referralCode!));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Affiliate ID ${nurse.referralCode} copied!')),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.cream,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: AppColors.brandLight),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(nurse.referralCode!,
                                                  style: const TextStyle(
                                                      fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brand)),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.copy, size: 12, color: AppColors.brand),
                                            ],
                                          ),
                                        ),
                                      ),
                                    if (nurse.providerCode?.isNotEmpty == true)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(nurse.providerCode!,
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  [
                                    nurse.qualification ?? 'Nurse',
                                    if (nurse.registrationNumber?.isNotEmpty == true) 'Reg: ${nurse.registrationNumber}',
                                  ].join(' · '),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.tealDark),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 2,
                                  children: [
                                    if (nurse.email?.isNotEmpty == true)
                                      Text(nurse.email!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                    if (nurse.phone?.isNotEmpty == true)
                                      Text(nurse.phone!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            if (_editing) {
                              _syncFromNurse(nurse);
                              _error = null;
                            }
                            _editing = !_editing;
                          });
                        },
                        icon: Icon(_editing ? Icons.close : Icons.edit, size: 16),
                        label: Text(_editing ? 'Cancel Edit' : 'Edit Profile'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_editing) _buildEditForm(nurse) else _buildViewMode(nurse, totalDocs, kyc),
        ],
      ),
    );
  }

  Widget _buildViewMode(NurseProfile nurse, int totalDocs, dynamic kyc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeading(icon: Icons.medical_services_outlined, title: 'Nursing Profile & Availability'),
                const Divider(height: 20),
                _DetailGrid(items: [
                  ('Qualification', nurse.qualification ?? '—'),
                  ('Registration No', nurse.registrationNumber ?? '—'),
                  ('Experience', '${nurse.experienceYears ?? 0} Years'),
                  ('Service Area', nurse.serviceArea?.isNotEmpty == true ? nurse.serviceArea! : '—'),
                  ('Hospital / Workplace', nurse.currentHospital?.isNotEmpty == true ? nurse.currentHospital! : '—'),
                  ('Status', nurse.availabilityStatus ?? '—'),
                ]),
                if (nurse.nursingSpecialties.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('SPECIALTIES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [for (final s in nurse.nursingSpecialties) Chip(label: Text(s, style: const TextStyle(fontSize: 11)))],
                  ),
                ],
                if (nurse.availableDays.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('AVAILABLE DAYS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [for (final d in nurse.availableDays) Chip(label: Text(d, style: const TextStyle(fontSize: 11)))],
                  ),
                ],
                if (nurse.bio?.isNotEmpty == true) ...[
                  const SizedBox(height: 12),
                  const Text('BIO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                    child: Text(nurse.bio!, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeading(icon: Icons.badge_outlined, title: 'NID & Billing Payout Account', color: AppColors.brand),
                const Divider(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('NID CARD NUMBER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                      Text(
                        nurse.nidNumber?.isNotEmpty == true ? nurse.nidNumber! : 'Not provided',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('PREFERRED PAYOUT METHOD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                const SizedBox(height: 6),
                if (nurse.payoutMethod == 'bkash')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F8),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFBCFE8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.phone_android, size: 16, color: Color(0xFFB80D57)),
                            SizedBox(width: 6),
                            Text('bKash Wallet', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB80D57))),
                          ],
                        ),
                        Text(nurse.bkashNumber ?? '—', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB80D57))),
                      ],
                    ),
                  )
                else if (nurse.payoutMethod == 'bank')
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: _DetailGrid(items: [
                      ('Bank Name', nurse.bankName ?? '—'),
                      ('Account Holder', nurse.bankAccountName ?? '—'),
                      ('Account Number', nurse.bankAccountNumber ?? '—'),
                      ('Branch', nurse.bankBranch ?? '—'),
                    ]),
                  )
                else
                  Text(
                    'Not set yet — tap Edit Profile to add bKash or Bank details.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SectionHeading(
                        icon: Icons.school_outlined,
                        title: 'Uploaded CV, NID & Certificates ($totalDocs)',
                        color: AppColors.brand,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _editing = true),
                      icon: const Icon(Icons.upload_file, size: 16),
                      label: const Text('Upload'),
                    ),
                  ],
                ),
                const Divider(height: 16),
                if (totalDocs == 0)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      'No CV, NID photos, or certificates uploaded yet. Tap Upload above to add them.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  )
                else ...[
                  if (kyc?.nidFront != null) _docTile(kyc!.nidFront!, 'NID Front Side'),
                  if (kyc?.nidBack != null) _docTile(kyc!.nidBack!, 'NID Back Side'),
                  if (kyc?.cv != null) _docTile(kyc!.cv!, 'Bio / CV (Resume)'),
                  for (int i = 0; i < (kyc?.educationalCertificates.length ?? 0); i++)
                    _docTile(kyc!.educationalCertificates[i], 'Educational Certificate ${i + 1}'),
                  for (int i = 0; i < (kyc?.trainingCertificates.length ?? 0); i++)
                    _docTile(kyc!.trainingCertificates[i], 'Training Certificate ${i + 1}'),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _docTile(KycFileItem file, String badge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(file.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined, color: AppColors.tealDark),
        title: Text(badge, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brand)),
        subtitle: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        trailing: OutlinedButton(
          onPressed: () => _previewFile(file, badge),
          child: const Text('View', style: TextStyle(fontSize: 11)),
        ),
      ),
    );
  }

  Widget _buildEditForm(NurseProfile nurse) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ErrorBanner(_error!),

              const _SectionHeading(icon: Icons.person_outline, title: '1. Nurse Account & Profile Photo'),
              const Divider(height: 18),
              SingleDocumentPickerField(
                label: 'Upload New Profile Photo (optional)',
                value: _photo,
                onChanged: (f) => setState(() => _photo = f),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                enabled: false,
                initialValue: nurse.email ?? '',
                decoration: const InputDecoration(labelText: 'Login Email (read-only)', filled: true, border: OutlineInputBorder()),
              ),

              const SizedBox(height: 20),
              const _SectionHeading(icon: Icons.medical_services_outlined, title: '2. Nursing Profile & Availability'),
              const Divider(height: 18),
              TextFormField(
                controller: _qualificationCtrl,
                decoration: const InputDecoration(labelText: 'Qualification *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _registrationNumberCtrl,
                decoration: const InputDecoration(labelText: 'Nursing Registration Number', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _experienceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Experience (Yrs)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _specialtiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nursing specialties (comma separated)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _serviceAreaCtrl,
                decoration: const InputDecoration(labelText: 'Service Area', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hospitalCtrl,
                decoration: const InputDecoration(labelText: 'Current Hospital / Workplace', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 14),
              const Text('Available Days', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (final day in _kDays)
                    FilterChip(
                      label: Text(day, style: const TextStyle(fontSize: 12)),
                      selected: _availableDays.contains(day),
                      onSelected: (_) => _toggleDay(day),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Short Bio', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emergencyContactCtrl,
                decoration: const InputDecoration(labelText: 'Emergency Contact', border: OutlineInputBorder()),
              ),

              const SizedBox(height: 20),
              const _SectionHeading(icon: Icons.account_balance_wallet_outlined, title: '3. Billing & Payout Method', color: AppColors.brand),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('bKash', style: TextStyle(fontSize: 13)),
                      value: 'bkash',
                      groupValue: _payoutMethod,
                      onChanged: (v) => setState(() => _payoutMethod = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Bank Transfer', style: TextStyle(fontSize: 13)),
                      value: 'bank',
                      groupValue: _payoutMethod,
                      onChanged: (v) => setState(() => _payoutMethod = v!),
                    ),
                  ),
                ],
              ),
              if (_payoutMethod == 'bkash')
                TextFormField(
                  controller: _bkashCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'bKash Number *', border: OutlineInputBorder()),
                  validator: (v) => (_payoutMethod == 'bkash' && (v == null || v.trim().isEmpty)) ? 'Required' : null,
                )
              else ...[
                TextFormField(
                  controller: _bankNameCtrl,
                  decoration: const InputDecoration(labelText: 'Bank Name *', border: OutlineInputBorder()),
                  validator: (v) => (_payoutMethod == 'bank' && (v == null || v.trim().isEmpty)) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _bankAccNameCtrl,
                  decoration: const InputDecoration(labelText: 'Account Holder Name *', border: OutlineInputBorder()),
                  validator: (v) => (_payoutMethod == 'bank' && (v == null || v.trim().isEmpty)) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _bankAccNumCtrl,
                  decoration: const InputDecoration(labelText: 'Account Number *', border: OutlineInputBorder()),
                  validator: (v) => (_payoutMethod == 'bank' && (v == null || v.trim().isEmpty)) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _bankBranchCtrl,
                  decoration: const InputDecoration(labelText: 'Branch', border: OutlineInputBorder()),
                ),
              ],

              const SizedBox(height: 20),
              const _SectionHeading(icon: Icons.upload_file_outlined, title: '4. NID, Bio (CV) & Certificates', color: AppColors.brand),
              const Divider(height: 18),
              TextFormField(
                controller: _nidCtrl,
                decoration: const InputDecoration(labelText: 'NID Card Number', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              SingleDocumentPickerField(
                label: 'Bio / CV (PDF/DOC/Image, optional)',
                value: _cvFile,
                allowedExtensions: const ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
                onChanged: (f) => setState(() => _cvFile = f),
              ),
              const SizedBox(height: 10),
              SingleDocumentPickerField(
                label: 'NID Front Side (optional)',
                value: _nidFront,
                onChanged: (f) => setState(() => _nidFront = f),
              ),
              const SizedBox(height: 10),
              SingleDocumentPickerField(
                label: 'NID Back Side (optional)',
                value: _nidBack,
                onChanged: (f) => setState(() => _nidBack = f),
              ),
              const SizedBox(height: 10),
              MultiDocumentPickerField(
                label: 'Educational Certificates (add more)',
                values: _eduCerts,
                onChanged: (files) => setState(() => _eduCerts = files),
              ),
              const SizedBox(height: 10),
              MultiDocumentPickerField(
                label: 'Training Certificates (add more)',
                values: _trnCerts,
                onChanged: (files) => setState(() => _trnCerts = files),
              ),

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () {
                              setState(() {
                                _syncFromNurse(nurse);
                                _editing = false;
                                _error = null;
                              });
                            },
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: LoadingButton(isLoading: _saving, onPressed: _save, label: 'Save All Changes'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeading({required this.icon, required this.title, this.color = AppColors.tealDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
      ],
    );
  }
}

class _DetailGrid extends StatelessWidget {
  final List<(String, String)> items;
  const _DetailGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      children: [
        for (final item in items)
          SizedBox(
            width: 145,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.$1.toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black45)),
                const SizedBox(height: 2),
                Text(item.$2, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
      ],
    );
  }
}

class _OwnFilePreviewDialog extends StatefulWidget {
  final KycFileItem file;
  final String badge;
  final Future<Uint8List> Function() loader;

  const _OwnFilePreviewDialog({required this.file, required this.badge, required this.loader});

  @override
  State<_OwnFilePreviewDialog> createState() => _OwnFilePreviewDialogState();
}

class _OwnFilePreviewDialogState extends State<_OwnFilePreviewDialog> {
  Uint8List? _bytes;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.loader();
      if (!mounted) return;
      setState(() {
        _bytes = data;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.firstErrorOrMessage;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.badge, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: 340,
        child: _loading
            ? const SizedBox(height: 140, child: Center(child: CircularProgressIndicator()))
            : _error != null
                ? ErrorBanner(_error!)
                : widget.file.isImage && _bytes != null
                    ? InteractiveViewer(child: Image.memory(_bytes!, fit: BoxFit.contain))
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.description_outlined, size: 48, color: AppColors.tealDark),
                          const SizedBox(height: 8),
                          Text(widget.file.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            'File loaded (${((_bytes?.length ?? 0) / 1024).toStringAsFixed(1)} KB).',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }
}
