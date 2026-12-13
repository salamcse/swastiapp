import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_exception.dart';
import '../../../models/patient.dart';
import '../../../models/public_booking.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../public_booking_repository.dart';

class BookTestScreen extends ConsumerStatefulWidget {
  const BookTestScreen({super.key});

  @override
  ConsumerState<BookTestScreen> createState() => _BookTestScreenState();
}

class _BookTestScreenState extends ConsumerState<BookTestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _age = TextEditingController();
  final _address = TextEditingController();
  final _area = TextEditingController();
  final _preferredDate = TextEditingController();
  final _preferredTime = TextEditingController();
  final _notes = TextEditingController();
  String _gender = Patient.genders.first;

  List<LabTestItem> _tests = [];
  final Set<int> _selectedTestIds = {};
  bool _isLoadingTests = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTests();
  }

  Future<void> _loadTests() async {
    try {
      final tests = await ref.read(publicBookingRepositoryProvider).labTests();
      setState(() => _tests = tests);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoadingTests = false);
    }
  }

  double get _subtotal {
    var total = 0.0;
    for (final t in _tests.where((t) => _selectedTestIds.contains(t.id))) {
      total += t.price + t.homeCollectionFee;
    }
    return total;
  }

  String get _selectedTestNames =>
      _tests.where((t) => _selectedTestIds.contains(t.id)).map((t) => t.name).join(', ');

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTestIds.isEmpty) {
      setState(() => _error = 'Select at least one test.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final receipt = await ref.read(publicBookingRepositoryProvider).createBooking({
        'type': 'home_collection',
        'service_type': 'pathology',
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        if (_email.text.isNotEmpty) 'email': _email.text.trim(),
        'gender': _gender,
        'age': int.tryParse(_age.text) ?? 0,
        if (_address.text.isNotEmpty) 'patient_address': _address.text.trim(),
        if (_area.text.isNotEmpty) 'service_area': _area.text.trim(),
        if (_preferredDate.text.isNotEmpty) 'preferred_date': _preferredDate.text.trim(),
        if (_preferredTime.text.isNotEmpty) 'preferred_time': _preferredTime.text.trim(),
        'subtotal': _subtotal,
        'notes': ['Tests: $_selectedTestNames', if (_notes.text.isNotEmpty) _notes.text.trim()].join('. '),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Test')),
      body: _isLoadingTests
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) ErrorBanner(_error!),
                  const Text('Select test(s)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ..._tests.map((test) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _selectedTestIds.contains(test.id),
                        title: Text(test.name),
                        subtitle: Text(
                          '${test.category ?? ''} · Tk ${test.price.toStringAsFixed(0)}'
                          '${test.homeCollectionFee > 0 ? ' + Tk ${test.homeCollectionFee.toStringAsFixed(0)} home collection' : ''}',
                        ),
                        onChanged: (selected) => setState(() {
                          if (selected == true) {
                            _selectedTestIds.add(test.id);
                          } else {
                            _selectedTestIds.remove(test.id);
                          }
                        }),
                      )),
                  if (_selectedTestIds.isNotEmpty) ...[
                    const Divider(),
                    Text('Subtotal: Tk ${_subtotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                  const SizedBox(height: 20),
                  const Text('Your details', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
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
                    controller: _address,
                    decoration: const InputDecoration(labelText: 'Collection address', border: OutlineInputBorder()),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _area,
                    decoration: const InputDecoration(labelText: 'Area', border: OutlineInputBorder()),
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
                  const SizedBox(height: 20),
                  LoadingButton(isLoading: _isSubmitting, onPressed: _submit, label: 'Confirm booking'),
                ],
              ),
            ),
    );
  }
}
