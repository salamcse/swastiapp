import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../models/doctor_portal.dart';
import '../../../widgets/error_banner.dart';
import '../doctor_portal_repository.dart';

class PrescriptionPrintScreen extends ConsumerStatefulWidget {
  final int prescriptionId;
  final DoctorPrescription? initialPrescription;
  final DoctorProfile? initialDoctor;
  final Map<String, String>? initialSite;

  const PrescriptionPrintScreen({
    super.key,
    required this.prescriptionId,
    this.initialPrescription,
    this.initialDoctor,
    this.initialSite,
  });

  @override
  ConsumerState<PrescriptionPrintScreen> createState() => _PrescriptionPrintScreenState();
}

class _PrescriptionPrintScreenState extends ConsumerState<PrescriptionPrintScreen> {
  DoctorPrescription? _prescription;
  DoctorProfile? _doctor;
  Map<String, String> _site = {};
  bool _loading = true;
  bool _sendingSms = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prescription = widget.initialPrescription;
    _doctor = widget.initialPrescription?.doctor ?? widget.initialDoctor;
    _site = widget.initialSite ?? {};
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _prescription == null;
      _error = null;
    });
    try {
      final result = await ref.read(doctorPortalRepositoryProvider).fetchPrescriptionForPrint(widget.prescriptionId);
      if (!mounted) return;
      setState(() {
        _prescription = result.prescription;
        _doctor = result.prescription.doctor ?? _doctor;
        _site = result.site;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.firstErrorOrMessage;
        _loading = false;
      });
    }
  }

  Future<void> _sendSms() async {
    final rx = _prescription;
    if (rx == null) return;
    setState(() => _sendingSms = true);
    try {
      final msg = await ref.read(doctorPortalRepositoryProvider).sendPrescriptionSms(rx.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.firstErrorOrMessage), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _sendingSms = false);
    }
  }

  String _formatPlainText(DoctorPrescription rx, DoctorProfile? doctor) {
    final buf = StringBuffer();
    buf.writeln(_site['site_name']?.isNotEmpty == true ? _site['site_name'] : 'Swasti Health');
    if (doctor != null) {
      buf.writeln('${doctor.name}${doctor.qualifications != null ? ' — ${doctor.qualifications}' : ''}');
      if (doctor.bmdcNumber != null && doctor.bmdcNumber!.isNotEmpty) {
        buf.writeln('BMDC Reg. No: ${doctor.bmdcNumber}');
      }
    }
    buf.writeln('Rx No: ${rx.prescriptionCode}');
    if (rx.patient != null) {
      buf.writeln('Patient: ${rx.patient!.name} (${rx.patient!.patientCode}) | Phone: ${rx.patient!.phone}');
    }
    if (rx.chiefComplaints?.isNotEmpty == true) buf.writeln('\nChief Complaints:\n${rx.chiefComplaints}');
    if (rx.history?.isNotEmpty == true) buf.writeln('\nHistory:\n${rx.history}');
    if (rx.vitals.isNotEmpty || rx.examinations?.isNotEmpty == true) {
      buf.writeln('\nOn Examinations (O/E):');
      rx.vitals.forEach((k, v) => buf.writeln('- ${k.toUpperCase()}: $v'));
      if (rx.examinations?.isNotEmpty == true) buf.writeln(rx.examinations);
    }
    if (rx.diagnosis?.isNotEmpty == true) buf.writeln('\nDiagnosis:\n${rx.diagnosis}');
    if (rx.investigations?.isNotEmpty == true) buf.writeln('\nInvestigations:\n${rx.investigations}');
    if (rx.medicines.isNotEmpty) {
      buf.writeln('\nRx:');
      for (int i = 0; i < rx.medicines.length; i++) {
        final m = rx.medicines[i];
        final details = [m.dosage, m.instructions, m.duration].where((s) => s.trim().isNotEmpty).join(' · ');
        buf.writeln('${i + 1}. ${m.name}${details.isNotEmpty ? ' — $details' : ''}');
      }
    }
    if (rx.advice?.isNotEmpty == true) buf.writeln('\nAdvice:\n${rx.advice}');
    if (rx.followUpDate?.isNotEmpty == true) buf.writeln('\nFollow-up Date: ${rx.followUpDate}');
    if (rx.followUpNotes?.isNotEmpty == true) buf.writeln('Follow-up Notes:\n${rx.followUpNotes}');
    return buf.toString().trim();
  }

  void _copyRx() {
    final rx = _prescription;
    if (rx == null) return;
    Clipboard.setData(ClipboardData(text: _formatPlainText(rx, _doctor)));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Formatted prescription copied to clipboard.')),
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    final d = DateTime.tryParse(raw);
    if (d == null) return raw;
    return DateFormat('dd/MM/yyyy').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final rx = _prescription;
    final doctor = _doctor;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(rx != null ? 'Rx ${rx.prescriptionCode}' : 'Prescription'),
        actions: [
          if (rx != null) ...[
            IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Copy formatted Rx',
              onPressed: _copyRx,
            ),
            IconButton(
              icon: _sendingSms
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.sms_outlined),
              tooltip: 'Send SMS to Patient',
              onPressed: _sendingSms ? null : _sendSms,
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : rx == null
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (_error != null) ErrorBanner(_error!),
                      FilledButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    if (_error != null) ErrorBanner(_error!),
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Header
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Image(image: AssetImage('assets/branding/logo.png'), width: 32, height: 32),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              _site['site_name']?.isNotEmpty == true ? _site['site_name']! : 'Swasti Health',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.brand,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _site['address']?.isNotEmpty == true ? _site['address']! : 'Dhaka, Bangladesh',
                                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                      ),
                                      if (_site['phone']?.isNotEmpty == true)
                                        Text(
                                          '${_site['phone']}${_site['email']?.isNotEmpty == true ? ' · ${_site['email']}' : ''}',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                if (doctor != null)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          doctor.name,
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                        ),
                                        if (doctor.qualifications?.isNotEmpty == true)
                                          Text(
                                            doctor.qualifications!,
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(fontSize: 11, color: Colors.black87),
                                          ),
                                        Text(
                                          [doctor.designation, doctor.specialtyName]
                                              .where((s) => s != null && s.isNotEmpty)
                                              .join(' · '),
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.brand,
                                          ),
                                        ),
                                        if (doctor.bmdcNumber?.isNotEmpty == true)
                                          Text(
                                            'BMDC Reg. No: ${doctor.bmdcNumber}',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const Divider(color: AppColors.brand, thickness: 2, height: 24),

                            // Patient Strip
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.cream,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.brandLight),
                              ),
                              child: Wrap(
                                spacing: 18,
                                runSpacing: 10,
                                children: [
                                  _StripField('PATIENT', rx.patient?.name ?? '—', bold: true),
                                  _StripField(
                                    'AGE / GENDER',
                                    '${rx.patient?.ageDisplay ?? '—'} / ${rx.patient?.gender ?? '—'}',
                                  ),
                                  _StripField(
                                    'PHONE / ID',
                                    '${rx.patient?.phone ?? '—'} (${rx.patient?.patientCode ?? ''})',
                                  ),
                                  _StripField(
                                    'DATE & RX NO.',
                                    '${_formatDate(rx.createdAt)} · ${rx.prescriptionCode}',
                                    highlight: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Clinical Findings
                            if (rx.chiefComplaints?.isNotEmpty == true)
                              _ClinicalBlock(title: 'CHIEF COMPLAINTS', body: rx.chiefComplaints!),
                            if (rx.history?.isNotEmpty == true) _ClinicalBlock(title: 'HISTORY', body: rx.history!),
                            if (rx.vitals.isNotEmpty || rx.examinations?.isNotEmpty == true) ...[
                              const Text(
                                'ON EXAMINATIONS (O/E)',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.6),
                              ),
                              const SizedBox(height: 4),
                              if (rx.vitals['bp'] != null)
                                Text(
                                  'BP: ${rx.vitals['bp']}${RegExp(r'mm\s*hg', caseSensitive: false).hasMatch(rx.vitals['bp']!) ? '' : ' mmHg'}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              if (rx.vitals['pulse'] != null)
                                Text(
                                  'Pulse: ${rx.vitals['pulse']}${RegExp(r'bpm', caseSensitive: false).hasMatch(rx.vitals['pulse']!) ? '' : ' bpm'}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              if (rx.vitals['temperature'] != null)
                                Text(
                                  'Temp: ${rx.vitals['temperature']}${RegExp(r'°[FC]', caseSensitive: false).hasMatch(rx.vitals['temperature']!) ? '' : ' °F'}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              if (rx.vitals['weight'] != null)
                                Text(
                                  'Weight: ${rx.vitals['weight']}${RegExp(r'\b(kg|lb)\b', caseSensitive: false).hasMatch(rx.vitals['weight']!) ? '' : ' kg'}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              if (rx.examinations?.isNotEmpty == true)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(rx.examinations!, style: const TextStyle(fontSize: 12)),
                                ),
                              const SizedBox(height: 12),
                            ],
                            if (rx.diagnosis?.isNotEmpty == true)
                              _ClinicalBlock(title: 'DIAGNOSIS', body: rx.diagnosis!, bold: true),
                            if (rx.investigations?.isNotEmpty == true)
                              _ClinicalBlock(title: 'INVESTIGATIONS', body: rx.investigations!),

                            const Divider(height: 24),

                            // Rx Medicines
                            const Text(
                              'Rx',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.brand),
                            ),
                            const SizedBox(height: 8),
                            if (rx.medicines.isEmpty)
                              const Text('No medicines listed.', style: TextStyle(color: Colors.grey, fontSize: 12))
                            else
                              for (int i = 0; i < rx.medicines.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${i + 1}. ${rx.medicines[i].name}',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Padding(
                                        padding: const EdgeInsets.only(left: 14),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                [rx.medicines[i].dosage, rx.medicines[i].instructions]
                                                    .where((s) => s.trim().isNotEmpty)
                                                    .join(' · '),
                                                style: const TextStyle(fontSize: 12, color: Colors.black87),
                                              ),
                                            ),
                                            if (rx.medicines[i].duration.trim().isNotEmpty)
                                              Text(
                                                ' — ${rx.medicines[i].duration}',
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                            // Advice
                            if (rx.advice?.isNotEmpty == true) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'ADVICE',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(rx.advice!, style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],

                            // Follow-up
                            if (rx.followUpDate?.isNotEmpty == true || rx.followUpNotes?.isNotEmpty == true) ...[
                              const SizedBox(height: 12),
                              if (rx.followUpDate?.isNotEmpty == true)
                                Text(
                                  'Follow-up Date: ${_formatDate(rx.followUpDate)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.brand,
                                  ),
                                ),
                              if (rx.followUpNotes?.isNotEmpty == true)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(rx.followUpNotes!, style: const TextStyle(fontSize: 12)),
                                ),
                            ],

                            const SizedBox(height: 28),
                            const Divider(),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Digitally generated via Swasti Health Doctor Portal',
                                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                                  ),
                                ),
                                if (doctor != null)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.only(top: 6),
                                        decoration: const BoxDecoration(
                                          border: Border(top: BorderSide(color: Colors.black45)),
                                        ),
                                        child: Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      ),
                                      if (doctor.bmdcNumber?.isNotEmpty == true)
                                        Text('BMDC: ${doctor.bmdcNumber}', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _copyRx,
                            icon: const Icon(Icons.copy, size: 18),
                            label: const Text('Copy Rx Text'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _sendingSms ? null : _sendSms,
                            icon: const Icon(Icons.sms_outlined, size: 18),
                            label: Text(_sendingSms ? 'Sending...' : 'Send SMS'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}

class _StripField extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool highlight;

  const _StripField(this.label, this.value, {this.bold = false, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black54)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: (bold || highlight) ? FontWeight.bold : FontWeight.w600,
            color: highlight ? AppColors.brand : Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _ClinicalBlock extends StatelessWidget {
  final String title;
  final String body;
  final bool bold;

  const _ClinicalBlock({required this.title, required this.body, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.6),
          ),
          const SizedBox(height: 3),
          Text(
            body,
            style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
