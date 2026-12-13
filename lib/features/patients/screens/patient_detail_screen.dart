import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_exception.dart';
import '../../../models/patient_detail.dart';
import '../../../models/patient_full_profile.dart';
import '../../../widgets/document_picker_field.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/status_chip.dart';
import '../patient_repository.dart';

class PatientDetailScreen extends ConsumerStatefulWidget {
  final int patientId;
  const PatientDetailScreen({super.key, required this.patientId});

  @override
  ConsumerState<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends ConsumerState<PatientDetailScreen> {
  PatientFullProfile? _profile;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final profile = await ref.read(patientRepositoryProvider).showFull(widget.patientId);
      setState(() => _profile = profile);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _recordConsent() async {
    String type = PatientConsent.types.first;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Record consent'),
          content: DropdownButtonFormField<String>(
            value: type,
            decoration: const InputDecoration(labelText: 'Consent type', border: OutlineInputBorder()),
            items: PatientConsent.types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setDialogState(() => type = v!),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, type), child: const Text('Record')),
          ],
        ),
      ),
    );
    if (result == null) return;
    try {
      await ref.read(patientRepositoryProvider).recordConsent(widget.patientId, consentType: result);
      _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  Future<void> _addAddress() async {
    final addressLine = TextEditingController();
    final areaName = TextEditingController();
    String type = PatientAddressEntry.types.first;
    bool isDefault = false;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add address'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                  items: PatientAddressEntry.types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDialogState(() => type = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressLine,
                  decoration: const InputDecoration(labelText: 'Address *', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: areaName,
                  decoration: const InputDecoration(labelText: 'Area', border: OutlineInputBorder()),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Set as default'),
                  value: isDefault,
                  onChanged: (v) => setDialogState(() => isDefault = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: addressLine.text.trim().isEmpty ? null : () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (submitted != true) return;
    try {
      await ref.read(patientRepositoryProvider).addAddress(
            widget.patientId,
            addressType: type,
            addressLine: addressLine.text.trim(),
            areaName: areaName.text.trim(),
            isDefault: isDefault,
          );
      _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  Future<void> _addMedicalRecord() async {
    final title = TextEditingController();
    final description = TextEditingController();
    String recordType = PatientMedicalRecord.types.first;
    File? attachment;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add medical record'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: recordType,
                  decoration: const InputDecoration(labelText: 'Record type', border: OutlineInputBorder()),
                  items: PatientMedicalRecord.types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDialogState(() => recordType = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                SingleDocumentPickerField(
                  label: 'Attachment (optional)',
                  value: attachment,
                  allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
                  onChanged: (f) => setDialogState(() => attachment = f),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: title.text.trim().isEmpty ? null : () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (submitted != true) return;
    try {
      await ref.read(patientRepositoryProvider).addMedicalRecord(
            widget.patientId,
            recordType: recordType,
            recordTitle: title.text.trim(),
            description: description.text.trim(),
            attachment: attachment,
          );
      _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _profile == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error ?? 'Not found'))),
      );
    }

    final profile = _profile!;
    final patient = profile.patient;
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          title: Text(patient.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final updated = await context.push<bool>('/patients/${patient.id}/edit', extra: patient);
                if (updated == true) _load();
              },
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Details'),
              Tab(text: 'Addresses'),
              Tab(text: 'Bookings'),
              Tab(text: 'Invoices'),
              Tab(text: 'Reports'),
              Tab(text: 'Prescriptions'),
              Tab(text: 'Complaints & Feedback'),
              Tab(text: 'Consents & Records'),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          child: TabBarView(
            children: [
              _detailsTab(patient),
              _addressesTab(profile.addresses),
              _bookingsTab(profile),
              _invoicesTab(profile),
              _reportsTab(profile),
              _prescriptionsTab(profile),
              _complaintsFeedbackTab(profile),
              _consentsRecordsTab(profile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailsTab(patient) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _row('Patient code', patient.patientCode),
        _row('Phone', patient.phone),
        if (patient.alternativeMobile != null) _row('Alt. mobile', patient.alternativeMobile!),
        if (patient.email != null) _row('Email', patient.email!),
        if (patient.gender != null) _row('Gender', patient.gender!),
        if (patient.dateOfBirth != null) _row('Date of birth', patient.dateOfBirth!),
        if (patient.address != null) _row('Address', patient.address!),
        if (patient.area != null) _row('Area', patient.area!),
        if (patient.emergencyContact != null) _row('Emergency contact', patient.emergencyContact!),
        if (patient.medicalAlerts != null) _row('Medical alerts', patient.medicalAlerts!),
        if (patient.referringDoctor != null) _row('Referring doctor', patient.referringDoctor!),
        if (patient.notes != null) _row('Notes', patient.notes!),
        _row('Active', patient.isActive ? 'Yes' : 'No'),
        _row('Total bookings', '${patient.bookingsCount ?? 0}'),
        _row('Total invoices', '${patient.invoicesCount ?? 0}'),
        _row('Total complaints', '${patient.complaintsCount ?? 0}'),
      ],
    );
  }

  Widget _addressesTab(List<PatientAddressEntry> addresses) {
    return Stack(
      children: [
        addresses.isEmpty
            ? const Center(child: Text('No addresses saved.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: addresses.length,
                itemBuilder: (context, index) {
                  final a = addresses[index];
                  return Card(
                    child: ListTile(
                      title: Text(a.addressLine),
                      subtitle: Text([a.addressType, a.areaName].where((e) => e != null && e.isNotEmpty).join(' · ')),
                      trailing: a.isDefault ? const Icon(Icons.star, color: Colors.amber) : null,
                    ),
                  );
                },
              ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(onPressed: _addAddress, child: const Icon(Icons.add)),
        ),
      ],
    );
  }

  Widget _bookingsTab(PatientFullProfile profile) {
    if (profile.bookings.isEmpty) return const Center(child: Text('No bookings yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: profile.bookings.length,
      itemBuilder: (context, index) {
        final booking = profile.bookings[index];
        return Card(
          child: ListTile(
            title: Text(booking.bookingCode),
            subtitle: Text('${booking.serviceType} · ${booking.preferredDate}'),
            trailing: StatusChip(booking.status),
            onTap: () => context.push('/bookings/${booking.id}'),
          ),
        );
      },
    );
  }

  Widget _invoicesTab(PatientFullProfile profile) {
    if (profile.invoices.isEmpty) return const Center(child: Text('No invoices yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: profile.invoices.length,
      itemBuilder: (context, index) {
        final invoice = profile.invoices[index];
        return Card(
          child: ListTile(
            title: Text(invoice.invoiceNumber),
            subtitle: Text('Total ${invoice.totalAmount.toStringAsFixed(2)} · Due ${invoice.dueAmount.toStringAsFixed(2)}'),
            trailing: StatusChip(invoice.status),
            onTap: () => context.push('/finance/invoices/${invoice.id}'),
          ),
        );
      },
    );
  }

  Widget _reportsTab(PatientFullProfile profile) {
    if (profile.pathologyOrders.isEmpty && profile.radiologyOrders.isEmpty) {
      return const Center(child: Text('No reports yet.'));
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (profile.pathologyOrders.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Pathology', style: TextStyle(fontWeight: FontWeight.bold))),
          ...profile.pathologyOrders.map((o) => Card(
                child: ListTile(
                  title: Text(o.testName ?? 'Pathology order'),
                  subtitle: Text(o.sampleId ?? 'No sample ID yet'),
                  trailing: StatusChip(o.stage),
                ),
              )),
        ],
        if (profile.radiologyOrders.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Radiology', style: TextStyle(fontWeight: FontWeight.bold))),
          ...profile.radiologyOrders.map((o) => Card(
                child: ListTile(
                  title: Text(o.serviceType.toUpperCase()),
                  subtitle: Text(o.appointmentDatetime ?? ''),
                  trailing: StatusChip(o.stage),
                ),
              )),
        ],
      ],
    );
  }

  Widget _prescriptionsTab(PatientFullProfile profile) {
    if (profile.prescriptions.isEmpty) return const Center(child: Text('No prescriptions yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: profile.prescriptions.length,
      itemBuilder: (context, index) {
        final rx = profile.prescriptions[index];
        return Card(
          child: ListTile(
            title: Text(rx.prescriptionCode),
            subtitle: Text([
              if (rx.doctorName != null) 'Dr. ${rx.doctorName}',
              if (rx.diagnosis != null) rx.diagnosis!,
            ].join(' · ')),
            trailing: StatusChip(rx.status),
          ),
        );
      },
    );
  }

  Widget _complaintsFeedbackTab(PatientFullProfile profile) {
    if (profile.complaints.isEmpty && profile.feedbacks.isEmpty) {
      return const Center(child: Text('No complaints or feedback yet.'));
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (profile.complaints.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Complaints', style: TextStyle(fontWeight: FontWeight.bold))),
          ...profile.complaints.map((c) => Card(
                child: ListTile(
                  title: Text(c.complaintNumber),
                  subtitle: Text(c.description ?? c.category ?? ''),
                  trailing: StatusChip(c.status),
                ),
              )),
        ],
        if (profile.feedbacks.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Feedback', style: TextStyle(fontWeight: FontWeight.bold))),
          ...profile.feedbacks.map((f) => Card(
                child: ListTile(
                  title: Text(f.rating != null ? '${f.rating}/5' : 'Feedback'),
                  subtitle: Text(f.comments ?? ''),
                ),
              )),
        ],
      ],
    );
  }

  Widget _consentsRecordsTab(PatientFullProfile profile) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Consents', style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton.icon(onPressed: _recordConsent, icon: const Icon(Icons.add), label: const Text('Record')),
              ],
            ),
            if (profile.consents.isEmpty)
              const Padding(padding: EdgeInsets.all(8), child: Text('No consents recorded.'))
            else
              ...profile.consents.map((c) => Card(
                    child: ListTile(
                      title: Text(c.consentType),
                      subtitle: Text('By ${c.consentedBy ?? '-'} on ${c.consentDate ?? '-'}'),
                      trailing: StatusChip(c.consentStatus),
                    ),
                  )),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Medical records', style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton.icon(onPressed: _addMedicalRecord, icon: const Icon(Icons.add), label: const Text('Add')),
              ],
            ),
            if (profile.medicalRecords.isEmpty)
              const Padding(padding: EdgeInsets.all(8), child: Text('No medical records yet.'))
            else
              ...profile.medicalRecords.map((r) => Card(
                    child: ListTile(
                      title: Text(r.recordTitle),
                      subtitle: Text([r.recordType, r.description ?? ''].where((e) => e.isNotEmpty).join(' · ')),
                      trailing: r.attachmentName != null ? const Icon(Icons.attach_file, size: 18) : null,
                    ),
                  )),
          ],
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 130, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
