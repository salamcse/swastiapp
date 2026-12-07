import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/patient.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../patients/patient_repository.dart';
import '../invoice_repository.dart';

class InvoiceFormScreen extends ConsumerStatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  ConsumerState<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends ConsumerState<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subtotal = TextEditingController(text: '0');
  final _discount = TextEditingController(text: '0');
  final _taxAmount = TextEditingController(text: '0');
  final _issueDate = TextEditingController();
  Patient? _patient;
  bool _isLoading = false;
  String? _error;

  Future<void> _pickPatient() async {
    final repo = ref.read(patientRepositoryProvider);
    final result = await repo.list(page: 1);
    if (!mounted) return;
    final patient = await showDialog<Patient>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select patient'),
        children: result.items
            .map((p) => SimpleDialogOption(onPressed: () => Navigator.pop(context, p), child: Text('${p.name} (${p.patientCode})')))
            .toList(),
      ),
    );
    if (patient != null) setState(() => _patient = patient);
  }

  Future<void> _submit() async {
    if (_patient == null) {
      setState(() => _error = 'Select a patient first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(invoiceRepositoryProvider).create({
        'patient_id': _patient!.id,
        'subtotal': double.tryParse(_subtotal.text) ?? 0,
        'discount': double.tryParse(_discount.text) ?? 0,
        'tax_amount': double.tryParse(_taxAmount.text) ?? 0,
        'issue_date': _issueDate.text.trim(),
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
      appBar: AppBar(title: const Text('New invoice')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(_error!),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_patient?.name ?? 'Select patient *'),
              subtitle: _patient != null ? Text(_patient!.patientCode) : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickPatient,
            ),
            const Divider(),
            TextFormField(
              controller: _issueDate,
              decoration: const InputDecoration(labelText: 'Issue date (YYYY-MM-DD) *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subtotal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Subtotal *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _discount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Discount', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _taxAmount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Tax amount', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: 'Create invoice'),
          ],
        ),
      ),
    );
  }
}
