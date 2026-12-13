import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../models/patient.dart';
import '../../../models/public_booking.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../public_booking_repository.dart';

class BookDoctorScreen extends ConsumerStatefulWidget {
  const BookDoctorScreen({super.key});

  @override
  ConsumerState<BookDoctorScreen> createState() => _BookDoctorScreenState();
}

class _BookDoctorScreenState extends ConsumerState<BookDoctorScreen> {
  List<PublicDoctor> _doctors = [];
  PublicDoctor? _selectedDoctor;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      final doctors = await ref.read(publicBookingRepositoryProvider).doctors();
      setState(() => _doctors = doctors);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Doctor')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error!))
              : _doctors.isEmpty
                  ? const Center(child: Text('No doctors available right now.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _doctors.length,
                      itemBuilder: (context, index) {
                        final doctor = _doctors[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: AppColors.brand, child: Icon(Icons.person, color: Colors.white)),
                            title: Text(doctor.name),
                            subtitle: Text([
                              if (doctor.specialtyName != null) doctor.specialtyName!,
                              if (doctor.designation != null) doctor.designation!,
                              'Tk ${doctor.consultationFee.toStringAsFixed(0)} · ${doctor.consultationMode}',
                            ].join(' · ')),
                            onTap: () => setState(() => _selectedDoctor = doctor),
                          ),
                        );
                      },
                    ),
      bottomSheet: _selectedDoctor == null
          ? null
          : _BookingFormSheet(doctor: _selectedDoctor!, onClose: () => setState(() => _selectedDoctor = null)),
    );
  }
}

class _BookingFormSheet extends ConsumerStatefulWidget {
  final PublicDoctor doctor;
  final VoidCallback onClose;
  const _BookingFormSheet({required this.doctor, required this.onClose});

  @override
  ConsumerState<_BookingFormSheet> createState() => _BookingFormSheetState();
}

class _BookingFormSheetState extends ConsumerState<_BookingFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _age = TextEditingController();
  final _preferredDate = TextEditingController();
  final _preferredTime = TextEditingController();
  final _notes = TextEditingController();
  String _gender = Patient.genders.first;
  bool _isSubmitting = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final receipt = await ref.read(publicBookingRepositoryProvider).createBooking({
        'type': 'appointment',
        'service_type': 'consultation',
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        if (_email.text.isNotEmpty) 'email': _email.text.trim(),
        'gender': _gender,
        'age': int.tryParse(_age.text) ?? 0,
        'doctor_id': widget.doctor.id,
        if (_preferredDate.text.isNotEmpty) 'preferred_date': _preferredDate.text.trim(),
        if (_preferredTime.text.isNotEmpty) 'preferred_time': _preferredTime.text.trim(),
        'subtotal': widget.doctor.consultationFee,
        if (_notes.text.isNotEmpty) 'notes': _notes.text.trim(),
      });
      if (mounted) context.pushReplacement('/booking-confirmation', extra: receipt);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [BoxShadow(blurRadius: 12, color: Colors.black26)],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Book Dr. ${widget.doctor.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(icon: const Icon(Icons.close), onPressed: widget.onClose),
                ],
              ),
              if (_error != null) ErrorBanner(_error!),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name *', border: OutlineInputBorder()),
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
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(labelText: 'Gender *', border: OutlineInputBorder()),
                      items: Patient.genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (v) => setState(() => _gender = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _age,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age *', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _preferredDate,
                decoration: const InputDecoration(labelText: 'Preferred date (YYYY-MM-DD)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _preferredTime,
                decoration: const InputDecoration(labelText: 'Preferred time', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              LoadingButton(isLoading: _isSubmitting, onPressed: _submit, label: 'Confirm booking (Tk ${widget.doctor.consultationFee.toStringAsFixed(0)})'),
            ],
          ),
        ),
      ),
    );
  }
}
