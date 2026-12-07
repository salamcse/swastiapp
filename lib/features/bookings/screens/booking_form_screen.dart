import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/booking.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../booking_repository.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({super.key});

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _serviceArea = TextEditingController();
  final _patientAddress = TextEditingController();
  final _referringDoctor = TextEditingController();
  final _preferredDate = TextEditingController();
  final _preferredTime = TextEditingController();
  final _notes = TextEditingController();
  final _subtotal = TextEditingController(text: '0');
  final _discount = TextEditingController(text: '0');
  final _visitCharge = TextEditingController(text: '0');
  final _taxAmount = TextEditingController(text: '0');
  String _serviceType = Booking.serviceTypes.first;
  String _bookingSource = 'admin_manual';
  bool _isLoading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(bookingRepositoryProvider).create({
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'service_type': _serviceType,
        'booking_source': _bookingSource,
        'preferred_date': _preferredDate.text.trim(),
        if (_preferredTime.text.isNotEmpty) 'preferred_time': _preferredTime.text.trim(),
        if (_serviceArea.text.isNotEmpty) 'service_area': _serviceArea.text.trim(),
        if (_patientAddress.text.isNotEmpty) 'patient_address': _patientAddress.text.trim(),
        if (_referringDoctor.text.isNotEmpty) 'referring_doctor': _referringDoctor.text.trim(),
        if (_notes.text.isNotEmpty) 'notes': _notes.text.trim(),
        'subtotal': double.tryParse(_subtotal.text) ?? 0,
        'discount': double.tryParse(_discount.text) ?? 0,
        'visit_charge': double.tryParse(_visitCharge.text) ?? 0,
        'tax_amount': double.tryParse(_taxAmount.text) ?? 0,
      });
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
      appBar: AppBar(title: const Text('New booking')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(_error!),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Patient name *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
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
            DropdownButtonFormField<String>(
              value: _serviceType,
              decoration: const InputDecoration(labelText: 'Service type *', border: OutlineInputBorder()),
              items: Booking.serviceTypes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _serviceType = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _bookingSource,
              decoration: const InputDecoration(labelText: 'Source *', border: OutlineInputBorder()),
              items: Booking.sources.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _bookingSource = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _preferredDate,
              decoration: const InputDecoration(labelText: 'Preferred date (YYYY-MM-DD) *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _preferredTime,
              decoration: const InputDecoration(labelText: 'Preferred time', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _serviceArea,
              decoration: const InputDecoration(labelText: 'Service area', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _patientAddress,
              decoration: const InputDecoration(labelText: 'Patient address', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referringDoctor,
              decoration: const InputDecoration(labelText: 'Referring doctor', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _subtotal,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Subtotal', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _discount,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Discount', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _visitCharge,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Visit charge', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _taxAmount,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tax amount', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: 'Create booking'),
          ],
        ),
      ),
    );
  }
}
