import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/provider.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../provider_repository.dart';

class ProviderFormScreen extends ConsumerStatefulWidget {
  final ServiceProvider? provider;
  const ProviderFormScreen({super.key, this.provider});

  @override
  ConsumerState<ProviderFormScreen> createState() => _ProviderFormScreenState();
}

class _ProviderFormScreenState extends ConsumerState<ProviderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.provider?.name);
  late final _phone = TextEditingController(text: widget.provider?.phone);
  late final _email = TextEditingController(text: widget.provider?.email);
  late final _qualification = TextEditingController(text: widget.provider?.qualification);
  late final _registrationNumber = TextEditingController(text: widget.provider?.registrationNumber);
  late final _serviceArea = TextEditingController(text: widget.provider?.serviceArea);
  late final _commissionRate = TextEditingController(text: widget.provider?.commissionRate.toString() ?? '0');
  late String _type = widget.provider?.type ?? ServiceProvider.types.first;
  late String _availabilityStatus = widget.provider?.availabilityStatus ?? ServiceProvider.availabilityStatuses.first;
  late String _verificationStatus = widget.provider?.verificationStatus ?? ServiceProvider.verificationStatuses.first;
  late String _paymentModel = widget.provider?.paymentModel ?? ServiceProvider.paymentModels.first;
  late bool _isActive = widget.provider?.isActive ?? true;
  bool _isLoading = false;
  String? _error;

  bool get _isEdit => widget.provider != null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final repo = ref.read(providerRepositoryProvider);
      if (_isEdit) {
        await repo.update(widget.provider!.id, {
          'availability_status': _availabilityStatus,
          'verification_status': _verificationStatus,
          if (_serviceArea.text.isNotEmpty) 'service_area': _serviceArea.text.trim(),
          'commission_rate': double.tryParse(_commissionRate.text) ?? 0,
          'is_active': _isActive,
        });
      } else {
        await repo.create({
          'name': _name.text.trim(),
          'type': _type,
          'phone': _phone.text.trim(),
          'email': _email.text.trim(),
          if (_qualification.text.isNotEmpty) 'qualification': _qualification.text.trim(),
          if (_registrationNumber.text.isNotEmpty) 'registration_number': _registrationNumber.text.trim(),
          if (_serviceArea.text.isNotEmpty) 'service_area': _serviceArea.text.trim(),
          'availability_status': _availabilityStatus,
          'payment_model': _paymentModel,
          'commission_rate': double.tryParse(_commissionRate.text) ?? 0,
        });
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
      appBar: AppBar(title: Text(_isEdit ? 'Edit provider' : 'New provider')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(_error!),
            if (!_isEdit) ...[
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Type *', border: OutlineInputBorder()),
                items: ServiceProvider.types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _type = v!),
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
                decoration: const InputDecoration(labelText: 'Email *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qualification,
                decoration: const InputDecoration(labelText: 'Qualification', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _registrationNumber,
                decoration: const InputDecoration(labelText: 'Registration number', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _paymentModel,
                decoration: const InputDecoration(labelText: 'Payment model *', border: OutlineInputBorder()),
                items: ServiceProvider.paymentModels.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (v) => setState(() => _paymentModel = v!),
              ),
              const SizedBox(height: 12),
            ] else
              DropdownButtonFormField<String>(
                value: _verificationStatus,
                decoration: const InputDecoration(labelText: 'Verification status *', border: OutlineInputBorder()),
                items: ServiceProvider.verificationStatuses.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                onChanged: (v) => setState(() => _verificationStatus = v!),
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _availabilityStatus,
              decoration: const InputDecoration(labelText: 'Availability status *', border: OutlineInputBorder()),
              items: ServiceProvider.availabilityStatuses.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
              onChanged: (v) => setState(() => _availabilityStatus = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _serviceArea,
              decoration: const InputDecoration(labelText: 'Service area', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commissionRate,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Commission rate', border: OutlineInputBorder()),
            ),
            if (_isEdit) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
            const SizedBox(height: 20),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: _isEdit ? 'Save changes' : 'Create provider'),
          ],
        ),
      ),
    );
  }
}
