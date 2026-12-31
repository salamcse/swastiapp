import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../widgets/document_picker_field.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../nurse_registration_repository.dart';

const _weekDays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

class NurseRegisterScreen extends ConsumerStatefulWidget {
  const NurseRegisterScreen({super.key});

  @override
  ConsumerState<NurseRegisterScreen> createState() => _NurseRegisterScreenState();
}

class _NurseRegisterScreenState extends ConsumerState<NurseRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirmation = TextEditingController();
  final _registrationNumber = TextEditingController();
  final _qualification = TextEditingController();
  final _experienceYears = TextEditingController();
  final _serviceArea = TextEditingController();
  final _currentHospital = TextEditingController();
  final _bkashNumber = TextEditingController();
  final _bankName = TextEditingController();
  final _bankAccountName = TextEditingController();
  final _bankAccountNumber = TextEditingController();
  final _bankBranch = TextEditingController();
  final _nidNumber = TextEditingController();
  final _bio = TextEditingController();
  final _nursingSpecialties = TextEditingController();
  final _emergencyContact = TextEditingController();
  final _affiliateRef = TextEditingController();
  String _payoutMethod = 'bkash';
  final Set<String> _availableDays = {'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'};

  File? _nidFront;
  File? _nidBack;
  List<File> _educationalCertificates = [];
  List<File> _trainingCertificates = [];

  bool _isSubmitting = false;
  String? _error;
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _passwordConfirmation.dispose();
    _registrationNumber.dispose();
    _qualification.dispose();
    _experienceYears.dispose();
    _serviceArea.dispose();
    _currentHospital.dispose();
    _bkashNumber.dispose();
    _bankName.dispose();
    _bankAccountName.dispose();
    _bankAccountNumber.dispose();
    _bankBranch.dispose();
    _nidNumber.dispose();
    _bio.dispose();
    _nursingSpecialties.dispose();
    _emergencyContact.dispose();
    _affiliateRef.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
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
      await ref.read(nurseRegistrationRepositoryProvider).register(
        {
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'phone': _phone.text.trim(),
          'password': _password.text,
          'password_confirmation': _passwordConfirmation.text,
          'registration_number': _registrationNumber.text.trim(),
          'qualification': _qualification.text.trim(),
          'experience_years': int.tryParse(_experienceYears.text) ?? 0,
          'service_area': _serviceArea.text.trim(),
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
          if (_emergencyContact.text.trim().isNotEmpty) 'emergency_contact': _emergencyContact.text.trim(),
          if (_nursingSpecialties.text.trim().isNotEmpty)
            'nursing_specialties': _nursingSpecialties.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
          'available_days': _availableDays.toList(),
          if (_affiliateRef.text.trim().isNotEmpty) 'affiliate_ref': _affiliateRef.text.trim(),
        },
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
      appBar: AppBar(title: const Text('Nurse registration')),
      body: Form(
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
            TextFormField(
              controller: _registrationNumber,
              decoration: const InputDecoration(labelText: 'Nursing registration number *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _qualification,
              decoration: const InputDecoration(labelText: 'Qualification *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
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
              controller: _serviceArea,
              decoration: const InputDecoration(labelText: 'Service area *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _currentHospital,
              decoration: const InputDecoration(labelText: 'Current hospital / workplace *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nursingSpecialties,
              decoration: const InputDecoration(
                labelText: 'Nursing specialties (comma separated)',
                hintText: 'e.g. Wound Care, ICU, Pediatric Care',
                border: OutlineInputBorder(),
              ),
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
                          } else {
                            _availableDays.remove(day);
                          }
                        }),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emergencyContact,
              decoration: const InputDecoration(labelText: 'Emergency contact (optional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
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
