import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/specialty.dart';
import '../../../widgets/document_picker_field.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../doctor_registration_repository.dart';

class DoctorRegisterScreen extends ConsumerStatefulWidget {
  const DoctorRegisterScreen({super.key});

  @override
  ConsumerState<DoctorRegisterScreen> createState() => _DoctorRegisterScreenState();
}

const _weekDays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

class _DoctorRegisterScreenState extends ConsumerState<DoctorRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirmation = TextEditingController();
  final _bmdcNumber = TextEditingController();
  final _qualifications = TextEditingController();
  final _designation = TextEditingController();
  final _experienceYears = TextEditingController();
  final _consultationFee = TextEditingController();
  final _serviceArea = TextEditingController();
  final _currentHospital = TextEditingController();
  final _bkashNumber = TextEditingController();
  final _bankName = TextEditingController();
  final _bankAccountName = TextEditingController();
  final _bankAccountNumber = TextEditingController();
  final _bankBranch = TextEditingController();
  final _nidNumber = TextEditingController();
  final _bio = TextEditingController();
  final _affiliateRef = TextEditingController();
  String _consultationMode = 'online';
  String _payoutMethod = 'bkash';
  final Set<String> _availableDays = {'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'};
  final Map<String, List<Map<String, String>>> _dayTimeSlots = {
    for (final d in _weekDays) d: [{'start': '10:00', 'end': '17:00'}],
  };

  File? _photo;
  File? _nidFront;
  File? _nidBack;
  List<File> _educationalCertificates = [];
  List<File> _trainingCertificates = [];

  List<Specialty> _specialties = [];
  int? _specialtyId;
  bool _isLoadingSpecialties = true;
  bool _isSubmitting = false;
  String? _error;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _passwordConfirmation.dispose();
    _bmdcNumber.dispose();
    _qualifications.dispose();
    _designation.dispose();
    _experienceYears.dispose();
    _consultationFee.dispose();
    _serviceArea.dispose();
    _currentHospital.dispose();
    _bkashNumber.dispose();
    _bankName.dispose();
    _bankAccountName.dispose();
    _bankAccountNumber.dispose();
    _bankBranch.dispose();
    _nidNumber.dispose();
    _bio.dispose();
    _affiliateRef.dispose();
    super.dispose();
  }

  Future<void> _loadSpecialties() async {
    try {
      final specialties = await ref.read(doctorRegistrationRepositoryProvider).specialties();
      setState(() {
        _specialties = specialties;
        if (specialties.isNotEmpty) _specialtyId = specialties.first.id;
      });
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoadingSpecialties = false);
    }
  }

  Future<void> _pickSlotTime(String day, int slotIndex, String field) async {
    final current = _dayTimeSlots[day]![slotIndex][field] ?? (field == 'start' ? '10:00' : '17:00');
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '10') ?? 10,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      _dayTimeSlots[day]![slotIndex][field] = formatted;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_specialtyId == null) {
      setState(() => _error = 'Select a specialty.');
      return;
    }
    if (_nidFront == null || _nidBack == null) {
      setState(() => _error = 'Upload both sides of your NID.');
      return;
    }
    if (_educationalCertificates.isEmpty) {
      setState(() => _error = 'Upload at least one educational certificate.');
      return;
    }
    if (_trainingCertificates.isEmpty) {
      setState(() => _error = 'Upload at least one training certificate.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await ref.read(doctorRegistrationRepositoryProvider).register(
        {
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'phone': _phone.text.trim(),
          'password': _password.text,
          'password_confirmation': _passwordConfirmation.text,
          'specialty_id': _specialtyId,
          'bmdc_number': _bmdcNumber.text.trim(),
          'qualifications': _qualifications.text.trim(),
          if (_designation.text.isNotEmpty) 'designation': _designation.text.trim(),
          'experience_years': int.tryParse(_experienceYears.text) ?? 0,
          'consultation_fee': int.tryParse(_consultationFee.text) ?? 0,
          'consultation_mode': _consultationMode,
          if (_serviceArea.text.isNotEmpty) 'service_area': _serviceArea.text.trim(),
          'current_hospital': _currentHospital.text.trim(),
          'payout_method': _payoutMethod,
          if (_payoutMethod == 'bkash') 'bkash_number': _bkashNumber.text.trim(),
          if (_payoutMethod == 'bank') ...{
            'bank_name': _bankName.text.trim(),
            'bank_account_name': _bankAccountName.text.trim(),
            'bank_account_number': _bankAccountNumber.text.trim(),
            if (_bankBranch.text.isNotEmpty) 'bank_branch': _bankBranch.text.trim(),
          },
          'nid_number': _nidNumber.text.trim(),
          'bio': _bio.text.trim(),
          if (_affiliateRef.text.trim().isNotEmpty) 'affiliate_ref': _affiliateRef.text.trim(),
          'available_days': _availableDays.toList(),
          'day_time_slots': {
            for (final day in _availableDays) day: _dayTimeSlots[day] ?? [{'start': '10:00', 'end': '17:00'}],
          },
        },
        photo: _photo,
        nidFront: _nidFront!,
        nidBack: _nidBack!,
        educationalCertificates: _educationalCertificates,
        trainingCertificates: _trainingCertificates,
      );
      setState(() => _submitted = true);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return Scaffold(
        appBar: AppBar(title: const Text('Registration submitted')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 56, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  'Thanks! Your registration has been submitted.\nAn admin will review and approve your account before you can log in.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to login')),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Doctor registration')),
      body: _isLoadingSpecialties
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) ErrorBanner(_error!),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Full name *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    decoration: const InputDecoration(labelText: 'Phone *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordConfirmation,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Confirm password *', border: OutlineInputBorder()),
                    validator: (v) => v != _password.text ? 'Passwords do not match' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _specialtyId,
                    decoration: const InputDecoration(labelText: 'Specialty *', border: OutlineInputBorder()),
                    items: _specialties.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setState(() => _specialtyId = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bmdcNumber,
                    decoration: const InputDecoration(labelText: 'BM&DC registration number *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _qualifications,
                    decoration: const InputDecoration(labelText: 'Qualifications *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _designation,
                    decoration: const InputDecoration(labelText: 'Designation', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _experienceYears,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Years of experience *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _consultationFee,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Consultation fee (BDT) *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _consultationMode,
                    decoration: const InputDecoration(labelText: 'Consultation mode *', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'online', child: Text('Online')),
                      DropdownMenuItem(value: 'offline', child: Text('Offline')),
                    ],
                    onChanged: (v) => setState(() => _consultationMode = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _serviceArea,
                    decoration: const InputDecoration(labelText: 'Service area', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _currentHospital,
                    decoration: const InputDecoration(labelText: 'Current hospital / workplace *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Payout method', style: TextStyle(fontWeight: FontWeight.w600)),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('bKash'),
                    value: 'bkash',
                    groupValue: _payoutMethod,
                    onChanged: (v) => setState(() => _payoutMethod = v!),
                  ),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Bank transfer'),
                    value: 'bank',
                    groupValue: _payoutMethod,
                    onChanged: (v) => setState(() => _payoutMethod = v!),
                  ),
                  if (_payoutMethod == 'bkash')
                    TextFormField(
                      controller: _bkashNumber,
                      decoration: const InputDecoration(labelText: 'bKash number *', border: OutlineInputBorder()),
                      validator: (v) => (_payoutMethod == 'bkash' && (v == null || v.isEmpty)) ? 'Required' : null,
                    )
                  else ...[
                    TextFormField(
                      controller: _bankName,
                      decoration: const InputDecoration(labelText: 'Bank name *', border: OutlineInputBorder()),
                      validator: (v) => (_payoutMethod == 'bank' && (v == null || v.isEmpty)) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bankAccountName,
                      decoration: const InputDecoration(labelText: 'Account name *', border: OutlineInputBorder()),
                      validator: (v) => (_payoutMethod == 'bank' && (v == null || v.isEmpty)) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bankAccountNumber,
                      decoration: const InputDecoration(labelText: 'Account number *', border: OutlineInputBorder()),
                      validator: (v) => (_payoutMethod == 'bank' && (v == null || v.isEmpty)) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bankBranch,
                      decoration: const InputDecoration(labelText: 'Branch', border: OutlineInputBorder()),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nidNumber,
                    decoration: const InputDecoration(labelText: 'NID number *', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  SingleDocumentPickerField(
                    label: 'Profile photo (optional)',
                    value: _photo,
                    onChanged: (f) => setState(() => _photo = f),
                  ),
                  const SizedBox(height: 12),
                  SingleDocumentPickerField(
                    label: 'NID front photo *',
                    value: _nidFront,
                    onChanged: (f) => setState(() => _nidFront = f),
                  ),
                  const SizedBox(height: 12),
                  SingleDocumentPickerField(
                    label: 'NID back photo *',
                    value: _nidBack,
                    onChanged: (f) => setState(() => _nidBack = f),
                  ),
                  const SizedBox(height: 16),
                  MultiDocumentPickerField(
                    label: 'Educational certificates *',
                    values: _educationalCertificates,
                    onChanged: (files) => setState(() => _educationalCertificates = files),
                  ),
                  const SizedBox(height: 16),
                  MultiDocumentPickerField(
                    label: 'Training certificates *',
                    values: _trainingCertificates,
                    onChanged: (files) => setState(() => _trainingCertificates = files),
                  ),
                  const SizedBox(height: 16),
                  const Text('Available days', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _weekDays
                        .map((day) => FilterChip(
                              label: Text(day),
                              selected: _availableDays.contains(day),
                              onSelected: (selected) => setState(() {
                                if (selected) {
                                  _availableDays.add(day);
                                  _dayTimeSlots.putIfAbsent(day, () => [{'start': '10:00', 'end': '17:00'}]);
                                } else {
                                  _availableDays.remove(day);
                                }
                              }),
                            ))
                        .toList(),
                  ),
                  if (_availableDays.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('Day-wise time slots', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    for (final day in _weekDays.where(_availableDays.contains))
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  TextButton.icon(
                                    onPressed: () => setState(() {
                                      _dayTimeSlots[day]!.add({'start': '18:00', 'end': '21:00'});
                                    }),
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Add slot', style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                              for (int i = 0; i < (_dayTimeSlots[day]?.length ?? 0); i++)
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _pickSlotTime(day, i, 'start'),
                                        child: Text('From ${_dayTimeSlots[day]![i]['start']}'),
                                      ),
                                    ),
                                    const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('–')),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _pickSlotTime(day, i, 'end'),
                                        child: Text('To ${_dayTimeSlots[day]![i]['end']}'),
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
                      ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _affiliateRef,
                    decoration: const InputDecoration(
                      labelText: 'Referral / Affiliate ID (optional)',
                      hintText: 'e.g. SD-XXXXX or SN-XXXXX',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bio,
                    decoration: const InputDecoration(labelText: 'Bio *', border: OutlineInputBorder()),
                    maxLines: 3,
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),
                  LoadingButton(isLoading: _isSubmitting, onPressed: _submit, label: 'Submit registration'),
                  const SizedBox(height: 8),
                  const Text(
                    'Your account stays inactive until an admin approves your registration.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
    );
  }
}
