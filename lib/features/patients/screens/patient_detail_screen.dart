import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_exception.dart';
import '../../../models/booking.dart';
import '../../../models/patient.dart';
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
  Patient? _patient;
  List<Booking> _bookings = [];
  List<Map<String, dynamic>> _reports = [];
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
    final repo = ref.read(patientRepositoryProvider);
    try {
      final patient = await repo.show(widget.patientId);
      final bookings = await repo.bookings(widget.patientId);
      final reports = await repo.reports(widget.patientId);
      setState(() {
        _patient = patient;
        _bookings = bookings;
        _reports = reports;
      });
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _patient == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error ?? 'Not found'))),
      );
    }

    final patient = _patient!;
    return DefaultTabController(
      length: 3,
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
          bottom: const TabBar(tabs: [Tab(text: 'Details'), Tab(text: 'Bookings'), Tab(text: 'Reports')]),
        ),
        body: TabBarView(
          children: [
            _detailsTab(patient),
            _bookingsTab(),
            _reportsTab(),
          ],
        ),
      ),
    );
  }

  Widget _detailsTab(Patient patient) {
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
      ],
    );
  }

  Widget _bookingsTab() {
    if (_bookings.isEmpty) return const Center(child: Text('No bookings yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _bookings.length,
      itemBuilder: (context, index) {
        final booking = _bookings[index];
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

  Widget _reportsTab() {
    if (_reports.isEmpty) return const Center(child: Text('No reports yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _reports.length,
      itemBuilder: (context, index) {
        final report = _reports[index];
        return Card(
          child: ListTile(
            title: Text(report['test_name']?.toString() ?? report['service_type']?.toString() ?? 'Report'),
            subtitle: Text(report['report_file']?.toString() ?? 'No file attached'),
          ),
        );
      },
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
