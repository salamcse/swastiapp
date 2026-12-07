import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/patient.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../patient_repository.dart';

class PatientFormScreen extends ConsumerStatefulWidget {
  final Patient? patient;
  const PatientFormScreen({super.key, this.patient});

  @override
  ConsumerState<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends ConsumerState<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.patient?.name);
  late final _phone = TextEditingController(text: widget.patient?.phone);
  late final _altMobile = TextEditingController(text: widget.patient?.alternativeMobile);
  late final _email = TextEditingController(text: widget.patient?.email);
  late final _address = TextEditingController(text: widget.patient?.address);
  late final _area = TextEditingController(text: widget.patient?.area);
  late final _emergencyContact = TextEditingController(text: widget.patient?.emergencyContact);
  late final _medicalAlerts = TextEditingController(text: widget.patient?.medicalAlerts);
  late final _referringDoctor = TextEditingController(text: widget.patient?.referringDoctor);
  late final _notes = TextEditingController(text: widget.patient?.notes);
  String? _gender;
  bool _isLoading = false;
  String? _error;

  bool get _isEdit => widget.patient != null;

  @override
  void initState() {
    super.initState();
    _gender = widget.patient?.gender;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final data = {
      'name': _name.text.trim(),
      'phone': _phone.text.trim(),
      if (_altMobile.text.isNotEmpty) 'alternative_mobile': _altMobile.text.trim(),
      if (_email.text.isNotEmpty) 'email': _email.text.trim(),
      if (_gender != null) 'gender': _gender,
      if (_address.text.isNotEmpty) 'address': _address.text.trim(),
      if (_area.text.isNotEmpty) 'area': _area.text.trim(),
      if (_emergencyContact.text.isNotEmpty) 'emergency_contact': _emergencyContact.text.trim(),
      if (_medicalAlerts.text.isNotEmpty) 'medical_alerts': _medicalAlerts.text.trim(),
      if (_referringDoctor.text.isNotEmpty) 'referring_doctor': _referringDoctor.text.trim(),
      if (_notes.text.isNotEmpty) 'notes': _notes.text.trim(),
    };
    try {
      final repo = ref.read(patientRepositoryProvider);
      if (_isEdit) {
        await repo.update(widget.patient!.id, data);
      } else {
        await repo.create({...data, 'record_consent': true});
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit patient' : 'New patient')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(_error!),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name *', border: OutlineInputBorder()),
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
              controller: _altMobile,
              decoration: const InputDecoration(labelText: 'Alternative mobile', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
              items: Patient.genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _gender = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _area,
              decoration: const InputDecoration(labelText: 'Area', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emergencyContact,
              decoration: const InputDecoration(labelText: 'Emergency contact', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _medicalAlerts,
              decoration: const InputDecoration(labelText: 'Medical alerts', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referringDoctor,
              decoration: const InputDecoration(labelText: 'Referring doctor', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: _isEdit ? 'Save changes' : 'Create patient'),
          ],
        ),
      ),
    );
  }
}
