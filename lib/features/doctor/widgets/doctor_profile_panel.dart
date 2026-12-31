import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../models/doctor_portal.dart';
import '../../../models/specialty.dart';
import '../../../widgets/document_picker_field.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../doctor_portal_repository.dart';

const _kDays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

/// Full Doctor Profile panel mirroring
/// `bdhealthplus_new/resources/js/components/doctor/doctor-profile-panel.tsx`:
/// - Hero header with photo, Affiliate ID copy, provider code, Edit Profile toggle
/// - View Mode: Clinical Profile & Weekly Schedule, NID & Billing Payout, Uploaded KYC/CV/Certificates gallery
/// - Edit Mode: 4-section form (Account/Photo, Clinical/Mode/Schedule, Billing/Payout, NID/CV/Certificates)
class DoctorProfilePanel extends ConsumerStatefulWidget {
  final DoctorProfile doctor;
  final List<Specialty> specialties;
  final DoctorAffiliateSummary? affiliateSummary;
  final Future<void> Function() onProfileSaved;
  final VoidCallback onOpenSecuritySettings;

  const DoctorProfilePanel({
    super.key,
    required this.doctor,
    required this.specialties,
    this.affiliateSummary,
    required this.onProfileSaved,
    required this.onOpenSecuritySettings,
  });

  @override
  ConsumerState<DoctorProfilePanel> createState() => _DoctorProfilePanelState();
}

class _DoctorProfilePanelState extends ConsumerState<DoctorProfilePanel> {
  final _formKey = GlobalKey<FormState>();
  bool _editing = false;
  bool _saving = false;
  String? _error;

  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bmdcCtrl;
  late TextEditingController _designationCtrl;
  late TextEditingController _qualificationsCtrl;
  late TextEditingController _experienceCtrl;
  late TextEditingController _feeCtrl;
  late TextEditingController _serviceAreaCtrl;
  late TextEditingController _hospitalCtrl;
  late TextEditingController _bioCtrl;
  late TextEditingController _nidCtrl;
  late TextEditingController _bkashCtrl;
  late TextEditingController _bankNameCtrl;
  late TextEditingController _bankAccNameCtrl;
  late TextEditingController _bankAccNumCtrl;
  late TextEditingController _bankBranchCtrl;

  int? _specialtyId;
  String _consultationMode = 'online';
  String _payoutMethod = 'bkash';
  List<String> _availableDays = [];
  Map<String, List<Map<String, String>>> _dayTimeSlots = {};

  File? _photo;
  File? _cvFile;
  File? _nidFront;
  File? _nidBack;
  List<File> _eduCerts = [];
  List<File> _trnCerts = [];

  @override
  void initState() {
    super.initState();
    _initControllers(widget.doctor);
  }

  @override
  void didUpdateWidget(covariant DoctorProfilePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.doctor != widget.doctor) {
      _syncFromDoctor(widget.doctor);
    }
  }

  void _initControllers(DoctorProfile d) {
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _bmdcCtrl = TextEditingController();
    _designationCtrl = TextEditingController();
    _qualificationsCtrl = TextEditingController();
    _experienceCtrl = TextEditingController();
    _feeCtrl = TextEditingController();
    _serviceAreaCtrl = TextEditingController();
    _hospitalCtrl = TextEditingController();
    _bioCtrl = TextEditingController();
    _nidCtrl = TextEditingController();
    _bkashCtrl = TextEditingController();
    _bankNameCtrl = TextEditingController();
    _bankAccNameCtrl = TextEditingController();
    _bankAccNumCtrl = TextEditingController();
    _bankBranchCtrl = TextEditingController();
    _syncFromDoctor(d);
  }

  void _syncFromDoctor(DoctorProfile d) {
    _nameCtrl.text = d.name;
    _phoneCtrl.text = d.phone ?? '';
    _bmdcCtrl.text = d.bmdcNumber ?? '';
    _designationCtrl.text = d.designation ?? 'Consultant';
    _qualificationsCtrl.text = d.qualifications ?? '';
    _experienceCtrl.text = d.experienceYears?.toString() ?? '';
    _feeCtrl.text = d.consultationFee.toString();
    _serviceAreaCtrl.text = d.serviceArea ?? '';
    _hospitalCtrl.text = d.currentHospital ?? '';
    _bioCtrl.text = d.bio ?? '';
    _nidCtrl.text = d.nidNumber ?? '';
    _bkashCtrl.text = d.bkashNumber ?? '';
    _bankNameCtrl.text = d.bankName ?? '';
    _bankAccNameCtrl.text = d.bankAccountName ?? '';
    _bankAccNumCtrl.text = d.bankAccountNumber ?? '';
    _bankBranchCtrl.text = d.bankBranch ?? '';

    _specialtyId = d.specialtyId;
    final mode = d.consultationMode ?? 'online';
    _consultationMode = (mode == 'offline' || mode == 'both') ? mode : 'online';
    _payoutMethod = d.payoutMethod == 'bank' ? 'bank' : 'bkash';

    final existingDays = d.availableDays.isNotEmpty
        ? List<String>.from(d.availableDays)
        : (d.dayTimeSlots.isNotEmpty
            ? d.dayTimeSlots.keys.toList()
            : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu']);
    _availableDays = existingDays;
    _dayTimeSlots = {
      for (final day in existingDays)
        day: (d.dayTimeSlots[day]?.isNotEmpty == true)
            ? d.dayTimeSlots[day]!.map((s) => Map<String, String>.from(s)).toList()
            : [{'start': '10:00', 'end': '17:00'}],
    };
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bmdcCtrl.dispose();
    _designationCtrl.dispose();
    _qualificationsCtrl.dispose();
    _experienceCtrl.dispose();
    _feeCtrl.dispose();
    _serviceAreaCtrl.dispose();
    _hospitalCtrl.dispose();
    _bioCtrl.dispose();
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
        _dayTimeSlots.remove(day);
      } else {
        _availableDays = _kDays.where((d) => _availableDays.contains(d) || d == day).toList();
        _dayTimeSlots.putIfAbsent(day, () => [{'start': '10:00', 'end': '17:00'}]);
      }
    });
  }

  void _copyFirstDayToAll() {
    if (_availableDays.length < 2) return;
    final first = _availableDays.first;
    final tpl = _dayTimeSlots[first] ?? [{'start': '10:00', 'end': '17:00'}];
    setState(() {
      for (final day in _availableDays) {
        _dayTimeSlots[day] = tpl.map((s) => Map<String, String>.from(s)).toList();
      }
    });
  }

  Future<void> _pickTime(String day, int index, String key) async {
    final raw = _dayTimeSlots[day]![index][key] ?? (key == 'start' ? '10:00' : '17:00');
    final parts = raw.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '10') ?? 10,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      _dayTimeSlots[day]![index][key] = formatted;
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
        if (_specialtyId != null) 'specialty_id': _specialtyId,
        'bmdc_number': _bmdcCtrl.text.trim(),
        'designation': _designationCtrl.text.trim(),
        'qualifications': _qualificationsCtrl.text.trim(),
        if (_experienceCtrl.text.trim().isNotEmpty) 'experience_years': int.tryParse(_experienceCtrl.text.trim()) ?? 0,
        'consultation_fee': int.tryParse(_feeCtrl.text.trim()) ?? 0,
        'consultation_mode': _consultationMode,
        'service_area': _serviceAreaCtrl.text.trim(),
        'current_hospital': _hospitalCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
        'available_days': _availableDays,
        'day_time_slots': {
          for (final d in _availableDays) d: _dayTimeSlots[d] ?? [{'start': '10:00', 'end': '17:00'}],
        },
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

      final res = await ref.read(doctorPortalRepositoryProvider).updateProfile(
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
        loader: () => ref.read(doctorPortalRepositoryProvider).fetchOwnFileBytes(file.fileId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    final affCode = widget.affiliateSummary?.affiliateCode ?? doc.referralCode;
    final kyc = doc.kycDocuments;
    final totalDocs = kyc?.totalCount ?? 0;

    return RefreshIndicator(
      onRefresh: widget.onProfileSaved,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Hero Header Card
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
                                : (doc.photoUrl != null ? NetworkImage(doc.photoUrl!) : null),
                            child: (_photo == null && doc.photoUrl == null)
                                ? Text(
                                    doctorInitials(doc.name),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.brand),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(doc.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (affCode != null && affCode.isNotEmpty)
                                      InkWell(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: affCode));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Affiliate ID $affCode copied!')),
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
                                              Text(affCode,
                                                  style: const TextStyle(
                                                      fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brand)),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.copy, size: 12, color: AppColors.brand),
                                            ],
                                          ),
                                        ),
                                      ),
                                    if (doc.providerCode?.isNotEmpty == true)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(doc.providerCode!,
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  [
                                    doc.specialtyName ?? 'Consultant',
                                    if (doc.designation?.isNotEmpty == true) doc.designation!,
                                    if (doc.bmdcNumber?.isNotEmpty == true) 'BMDC: ${doc.bmdcNumber}',
                                  ].join(' · '),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.tealDark),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 2,
                                  children: [
                                    if (doc.email?.isNotEmpty == true)
                                      Text(doc.email!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                    if (doc.phone?.isNotEmpty == true)
                                      Text(doc.phone!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {
                                setState(() {
                                  if (_editing) {
                                    _syncFromDoctor(doc);
                                    _error = null;
                                  }
                                  _editing = !_editing;
                                });
                              },
                              icon: Icon(_editing ? Icons.close : Icons.edit, size: 16),
                              label: Text(_editing ? 'Cancel Edit' : 'Edit Profile'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: widget.onOpenSecuritySettings,
                            icon: const Icon(Icons.lock_outline, size: 16),
                            label: const Text('Password'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_editing) _buildEditForm(doc) else _buildViewMode(doc, kyc, totalDocs),
        ],
      ),
    );
  }

  Widget _buildViewMode(DoctorProfile doc, DoctorKycDocuments? kyc, int totalDocs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card 1: Clinical Profile & Weekly Schedule
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeading(icon: Icons.medical_services_outlined, title: 'Clinical Profile & Weekly Schedule'),
                const Divider(height: 20),
                _DetailGrid(items: [
                  ('Department / Specialty', doc.specialtyName ?? '—'),
                  ('BMDC Number', doc.bmdcNumber ?? '—'),
                  ('Qualifications', doc.qualifications ?? '—'),
                  ('Designation', doc.designation ?? 'Consultant'),
                  ('Experience', '${doc.experienceYears ?? 0} Years'),
                  (
                    'Fee & Mode',
                    '৳${doc.consultationFee} (${(doc.consultationMode ?? 'online').toUpperCase()})',
                  ),
                  ('Service Area', doc.serviceArea?.isNotEmpty == true ? doc.serviceArea! : 'Online'),
                  ('Hospital / Chamber', doc.currentHospital?.isNotEmpty == true ? doc.currentHospital! : '—'),
                ]),
                if (doc.dayTimeSlots.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('WEEKLY SCHEDULE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final e in doc.dayTimeSlots.entries)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${e.key}: ${e.value.map((s) => '${s['start']}–${s['end']}').join(', ')}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ] else if (doc.availableDays.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    children: [for (final d in doc.availableDays) Chip(label: Text(d, style: const TextStyle(fontSize: 11)))],
                  ),
                ],
                if (doc.bio?.isNotEmpty == true) ...[
                  const SizedBox(height: 12),
                  const Text('BIO / CHAMBER DETAILS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(doc.bio!, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Card 2: NID & Billing Payout Account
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
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('NID CARD NUMBER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                      Text(
                        doc.nidNumber?.isNotEmpty == true ? doc.nidNumber! : 'Not provided',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('PREFERRED PAYOUT METHOD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                const SizedBox(height: 6),
                if (doc.payoutMethod == 'bkash')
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
                        Text(doc.bkashNumber ?? '—',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB80D57))),
                      ],
                    ),
                  )
                else if (doc.payoutMethod == 'bank')
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: _DetailGrid(items: [
                      ('Bank Name', doc.bankName ?? '—'),
                      ('Account Holder', doc.bankAccountName ?? '—'),
                      ('Account Number', doc.bankAccountNumber ?? '—'),
                      ('Branch', doc.bankBranch ?? '—'),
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

        // Card 3: Uploaded Bio (CV), NID & Certificates Gallery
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

  Widget _buildEditForm(DoctorProfile doc) {
    final validSpecialtyId = widget.specialties.any((s) => s.id == _specialtyId) ? _specialtyId : null;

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

              // Section 1: Account & Photo
              const _SectionHeading(icon: Icons.person_outline, title: '1. Doctor Account & Profile Photo'),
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
                initialValue: doc.email ?? '',
                decoration: const InputDecoration(
                  labelText: 'Login Email (read-only)',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
              ),

              // Section 2: Clinical Profile, Mode & Weekly Schedule
              const SizedBox(height: 20),
              const _SectionHeading(icon: Icons.medical_services_outlined, title: '2. Clinical Profile, Mode & Schedule'),
              const Divider(height: 18),
              const Text('Consultation Mode *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final entry in [('online', 'Online'), ('offline', 'Offline'), ('both', 'Both')])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: _consultationMode == entry.$1,
                      onSelected: (_) => setState(() => _consultationMode = entry.$1),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.specialties.isNotEmpty) ...[
                DropdownButtonFormField<int>(
                  value: validSpecialtyId,
                  decoration: const InputDecoration(labelText: 'Department / Specialty', border: OutlineInputBorder()),
                  items: widget.specialties
                      .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _specialtyId = v),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _bmdcCtrl,
                decoration: const InputDecoration(labelText: 'BMDC Registration Number *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qualificationsCtrl,
                decoration: const InputDecoration(labelText: 'Qualifications *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _designationCtrl,
                decoration: const InputDecoration(labelText: 'Designation', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _experienceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Experience (Yrs)', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _feeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Fee (BDT) *', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _serviceAreaCtrl,
                decoration: const InputDecoration(labelText: 'Service Area', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hospitalCtrl,
                decoration: const InputDecoration(labelText: 'Current Hospital / Chamber', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 14),

              // Weekly Availability & Day-wise Time Slots
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Weekly Availability', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  if (_availableDays.length > 1)
                    TextButton(
                      onPressed: _copyFirstDayToAll,
                      child: Text('Apply ${_availableDays.first} to all', style: const TextStyle(fontSize: 11)),
                    ),
                ],
              ),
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
              const SizedBox(height: 8),
              for (final day in _availableDays)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(day, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brand)),
                          TextButton.icon(
                            onPressed: () => setState(() {
                              _dayTimeSlots[day]!.add({'start': '16:00', 'end': '20:00'});
                            }),
                            icon: const Icon(Icons.add, size: 15),
                            label: const Text('Add Slot', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                      for (int i = 0; i < (_dayTimeSlots[day]?.length ?? 0); i++)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pickTime(day, i, 'start'),
                                child: Text(_dayTimeSlots[day]![i]['start'] ?? '10:00'),
                              ),
                            ),
                            const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('–')),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pickTime(day, i, 'end'),
                                child: Text(_dayTimeSlots[day]![i]['end'] ?? '17:00'),
                              ),
                            ),
                            if (_dayTimeSlots[day]!.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                onPressed: () => setState(() => _dayTimeSlots[day]!.removeAt(i)),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Short Bio / Chamber Details', border: OutlineInputBorder()),
              ),

              // Section 3: Billing & Payout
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

              // Section 4: NID, CV & Certificates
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
                                _syncFromDoctor(doc);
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
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ),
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
