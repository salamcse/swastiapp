import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../core/providers.dart';
import '../../../models/doctor_portal.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/status_chip.dart';
import '../../../widgets/whatsapp_call_sheet.dart';
import '../doctor_portal_repository.dart';
import '../rx_catalog.dart';
import '../widgets/doctor_profile_panel.dart';
import '../widgets/rx_clinical_pickers.dart';
import '../widgets/rx_medicine_followup_pickers.dart';
import 'doctor_settings_screen.dart';
import 'prescription_print_screen.dart';

/// Complete Doctor Portal matching `bdhealthplus_new`'s web `/doctor` portal:
/// 1. Booked Patients (appointments booked with this doctor)
/// 2. Digital Prescription Pad (all 8 clinical pickers, templates, draft/final, SMS, view/print)
/// 3. Prescriptions History (search, resume/edit, SMS, view/print, delete drafts)
class DoctorPortalScreen extends ConsumerStatefulWidget {
  final bool isRootHome;
  final int initialTab;

  const DoctorPortalScreen({super.key, this.isRootHome = false, this.initialTab = 0});

  @override
  ConsumerState<DoctorPortalScreen> createState() => _DoctorPortalScreenState();
}

class _DoctorPortalScreenState extends ConsumerState<DoctorPortalScreen> {
  DoctorPortalData? _portal;
  bool _loading = true;
  String? _error;

  late int _tabIndex; // 0 = Booked Patients, 1 = Rx Pad, 2 = Prescriptions
  bool _initializedDefaultTab = false;

  // Search filters
  final _bookingSearchCtrl = TextEditingController();
  final _rxSearchCtrl = TextEditingController();

  // Digital Rx Pad state
  DoctorAppointment? _activeBooking;
  DoctorPrescription? _editingRx;
  int? _selectedPatientId;
  List<ComplaintItem> _complaints = [];
  List<HistoryItem> _histories = [];
  GeneralExamState _exam = const GeneralExamState();
  List<DiagnosisItem> _diagnoses = [];
  List<InvestigationItem> _investigations = [];
  List<PrescribedMedicine> _medicines = [];
  List<AdviceItem> _advices = [];
  FollowUpState _followUp = const FollowUpState();

  bool _submitting = false;
  DoctorPrescription? _lastSavedRx;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
    _loadPortal();
  }

  @override
  void dispose() {
    _bookingSearchCtrl.dispose();
    _rxSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPortal({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await ref.read(doctorPortalRepositoryProvider).fetchPortal();
      if (!mounted) return;
      setState(() {
        _portal = data;
        _loading = false;
        _error = null;
        if (!_initializedDefaultTab) {
          _initializedDefaultTab = true;
          if (widget.initialTab == 0 && data.appointments.isEmpty) {
            _tabIndex = 1; // Mirror web default: open pad if no booked patients yet
          }
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.firstErrorOrMessage;
        _loading = false;
      });
    } catch (e) {
      // Anything else (e.g. a response-shape mismatch while this feature is
      // new) must still clear the spinner — otherwise the screen is stuck on
      // "loading" forever with no way out.
      if (!mounted) return;
      setState(() {
        _error = 'Something went wrong loading the Doctor Portal. Tap retry.';
        _loading = false;
      });
    }
  }

  DoctorPatient? get _selectedPatient {
    final portal = _portal;
    if (portal == null) return null;
    if (_selectedPatientId != null) {
      for (final p in portal.patients) {
        if (p.id == _selectedPatientId) return p;
      }
    }
    return _activeBooking?.patient;
  }

  String get _displayPatientName => _selectedPatient?.name ?? _activeBooking?.name ?? '';
  String? get _displayPatientAge => _selectedPatient?.ageDisplay;
  String get _displayPatientGender => _selectedPatient?.gender ?? '';
  String get _displayPatientPhone => _selectedPatient?.phone ?? _activeBooking?.phone ?? '';

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }

  void _resetPad({bool switchToPad = true}) {
    setState(() {
      _activeBooking = null;
      _editingRx = null;
      _selectedPatientId = null;
      _complaints = [];
      _histories = [];
      _exam = const GeneralExamState();
      _diagnoses = [];
      _investigations = [];
      _medicines = [];
      _advices = [];
      _followUp = const FollowUpState();
      if (switchToPad) _tabIndex = 1;
    });
  }

  void _openPadForBooking(DoctorAppointment appt) {
    final note = appt.notes?.trim() ?? '';
    setState(() {
      _editingRx = null;
      _activeBooking = appt;
      _selectedPatientId = appt.patientId;
      _complaints = (note.isNotEmpty && !note.startsWith('Home Doctor Visit'))
          ? [ComplaintItem(id: 'cc-note-${appt.id}', name: note)]
          : [];
      _histories = [];
      _exam = const GeneralExamState();
      _diagnoses = [];
      _investigations = [];
      _medicines = [];
      _advices = [];
      _followUp = const FollowUpState();
      _tabIndex = 1;
    });
  }

  void _openPadForEdit(DoctorPrescription rx) {
    DoctorAppointment? linkedBooking;
    if (rx.bookingId != null && _portal != null) {
      for (final a in _portal!.appointments) {
        if (a.id == rx.bookingId) {
          linkedBooking = a;
          break;
        }
      }
    }

    final pd = rx.padData;
    if (pd != null) {
      final rawFollowDate = pd.followUp.date.isNotEmpty
          ? pd.followUp.date
          : (rx.followUpDate != null && rx.followUpDate!.length >= 10 ? rx.followUpDate!.substring(0, 10) : '');
      final followNotes = pd.followUp.notes.isNotEmpty
          ? pd.followUp.notes
          : (rx.followUpNotes?.split('\n').where((e) => e.trim().isNotEmpty).toList() ?? []);
      setState(() {
        _editingRx = rx;
        _activeBooking = linkedBooking;
        _selectedPatientId = rx.patientId;
        _complaints = List.of(pd.complaints);
        _histories = List.of(pd.histories);
        _exam = pd.exam;
        _diagnoses = List.of(pd.diagnoses);
        _investigations = List.of(pd.investigations);
        _medicines = List.of(pd.medicines);
        _advices = List.of(pd.advices);
        _followUp = pd.followUp.copyWith(date: rawFollowDate, notes: followNotes);
        _tabIndex = 1;
      });
    } else {
      setState(() {
        _editingRx = rx;
        _activeBooking = linkedBooking;
        _selectedPatientId = rx.patientId;
        _complaints = (rx.chiefComplaints ?? '')
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => ComplaintItem(id: 'cc-flat-${e.key}', name: e.value))
            .toList();
        _histories = (rx.history ?? '')
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => HistoryItem(id: 'h-flat-${e.key}', name: e.value))
            .toList();
        _exam = const GeneralExamState();
        _diagnoses = (rx.diagnosis ?? '')
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => DiagnosisItem(id: 'dx-flat-${e.key}', name: e.value))
            .toList();
        _investigations = (rx.investigations ?? '')
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => InvestigationItem(id: 'inv-flat-${e.key}', name: e.value))
            .toList();
        _medicines = rx.medicines
            .asMap()
            .entries
            .map((e) => PrescribedMedicine(
                  id: 'med-flat-${e.key}',
                  brand: e.value.name,
                  prefix: '',
                  durationValue: e.value.duration.isNotEmpty ? e.value.duration : '৭',
                  timing: e.value.instructions,
                ))
            .toList();
        _advices = (rx.advice ?? '')
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList()
            .asMap()
            .entries
            .map((e) => AdviceItem(id: 'adv-flat-${e.key}', text: e.value))
            .toList();
        _followUp = FollowUpState(
          date: rx.followUpDate != null && rx.followUpDate!.length >= 10 ? rx.followUpDate!.substring(0, 10) : '',
          notes: rx.followUpNotes?.split('\n').where((l) => l.trim().isNotEmpty).toList() ?? [],
        );
        _tabIndex = 1;
      });
    }
  }

  void _applyTemplate(BuiltinPadTemplate tpl) {
    final pd = tpl.padData;
    setState(() {
      _complaints = pd.complaints.map((c) => c.copyWith(id: nextRxId('cc'))).toList();
      _histories = pd.histories.map((h) => h.copyWith(id: nextRxId('h'))).toList();
      _diagnoses = pd.diagnoses.map((d) => d.copyWith(id: nextRxId('dx'))).toList();
      _investigations = pd.investigations.map((i) => i.copyWith(id: nextRxId('inv'))).toList();
      _medicines = pd.medicines.map((m) => m.copyWith(id: nextRxId('med'))).toList();
      _advices = pd.advices.map((a) => a.copyWith(id: nextRxId('adv'))).toList();
    });
    _showSnack('Applied template "${tpl.name}"');
  }

  Future<void> _saveAsTemplate() async {
    if (_medicines.isEmpty && _diagnoses.isEmpty) {
      _showSnack('Add at least a diagnosis or medicine before saving a template.', isError: true);
      return;
    }
    final defaultName = _diagnoses.isNotEmpty
        ? _diagnoses.map((d) => d.name).join(', ')
        : 'Template ${(_portal?.templates.length ?? 0) + 1}';

    final nameCtrl = TextEditingController(text: defaultName);
    final chosenName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save as Rx Template'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Template name', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final clean = nameCtrl.text.trim();
              if (clean.isEmpty) return;
              Navigator.pop(ctx, clean);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (chosenName == null || chosenName.isEmpty) return;

    try {
      final res = await ref.read(doctorPortalRepositoryProvider).createTemplate(
            name: chosenName,
            padData: PrescriptionPadData(
              complaints: _complaints,
              histories: _histories,
              diagnoses: _diagnoses,
              investigations: _investigations,
              medicines: _medicines,
              advices: _advices,
            ),
          );
      _showSnack(res.message);
      await _loadPortal(silent: true);
    } on ApiException catch (e) {
      _showSnack(e.firstErrorOrMessage, isError: true);
    } catch (_) {
      _showSnack('Could not save the template. Please try again.', isError: true);
    }
  }

  Future<void> _deleteTemplate(int templateId) async {
    try {
      final msg = await ref.read(doctorPortalRepositoryProvider).deleteTemplate(templateId);
      _showSnack(msg);
      await _loadPortal(silent: true);
    } on ApiException catch (e) {
      _showSnack(e.firstErrorOrMessage, isError: true);
    } catch (_) {
      _showSnack('Could not delete the template. Please try again.', isError: true);
    }
  }

  void _moveInvestigationsToHistory() {
    if (_investigations.isEmpty) return;
    final added = _investigations
        .map((inv) => HistoryItem(
              id: nextRxId('hist-inv'),
              category: 'Investigation',
              name: inv.result.trim().isNotEmpty ? '${inv.name}: ${inv.result}' : inv.name,
              note: inv.instruction,
            ))
        .toList();
    setState(() => _histories = [..._histories, ...added]);
    _showSnack('Moved ${added.length} investigation(s) to History');
  }

  Future<void> _sendSmsFromPad() async {
    if (_editingRx != null) {
      await _sendSmsForPrescription(_editingRx!.id);
      return;
    }
    if (_displayPatientPhone.isEmpty) {
      _showSnack('Select a patient with a mobile number to send SMS.', isError: true);
      return;
    }
    final doctor = _portal?.doctor;
    final medsText = _medicines.asMap().entries.map((e) {
      final f = formatMedicineDisplay(e.value);
      return '${e.key + 1}. ${f.title} — ${f.dosage}${f.duration.isNotEmpty ? ' (${f.duration})' : ''}';
    }).join('\n');
    final body = [
      'Swasti Health Rx — ${doctor?.name ?? ''}',
      'Patient: $_displayPatientName',
      if (_diagnoses.isNotEmpty) 'Dx: ${serializeDiagnoses(_diagnoses)}',
      if (medsText.isNotEmpty) 'Rx:\n$medsText',
      if (_followUp.date.isNotEmpty) 'Follow-up: ${_followUp.date}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: body));
    _showSnack('Prescription SMS prepared for $_displayPatientPhone (copied to clipboard). Save Rx to log SMS in DB.');
  }

  Future<void> _sendSmsForPrescription(int rxId) async {
    try {
      final msg = await ref.read(doctorPortalRepositoryProvider).sendPrescriptionSms(rxId);
      _showSnack(msg);
    } on ApiException catch (e) {
      _showSnack(e.firstErrorOrMessage, isError: true);
    } catch (_) {
      _showSnack('Could not send the SMS. Please try again.', isError: true);
    }
  }

  Future<void> _deleteDraftPrescription(DoctorPrescription rx) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete draft?'),
        content: Text('Delete draft prescription ${rx.prescriptionCode}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final msg = await ref.read(doctorPortalRepositoryProvider).deletePrescription(rx.id);
      if (_editingRx?.id == rx.id) _resetPad(switchToPad: false);
      _showSnack(msg);
      await _loadPortal(silent: true);
    } on ApiException catch (e) {
      _showSnack(e.firstErrorOrMessage, isError: true);
    } catch (_) {
      _showSnack('Could not delete the draft. Please try again.', isError: true);
    }
  }

  Future<void> _submitPrescription(String mode) async {
    // mode: 'final' | 'draft' | 'print'
    if (_selectedPatientId == null && _activeBooking?.id == null && _editingRx?.patientId == null) {
      _showSnack('Please select a patient from Booked Patients or Search Patients first.', isError: true);
      _openPatientPicker();
      return;
    }
    if (mode != 'draft' && _medicines.isEmpty) {
      _showSnack('Tap Rx, + to add at least one medicine before saving.', isError: true);
      _openMedicinePicker();
      return;
    }

    final examSerialized = serializeExaminations(_exam);
    final padData = PrescriptionPadData(
      complaints: _complaints,
      histories: _histories,
      exam: _exam,
      diagnoses: _diagnoses,
      investigations: _investigations,
      medicines: _medicines,
      advices: _advices,
      followUp: _followUp,
    );

    final ccText = serializeComplaints(_complaints);
    final histText = serializeHistory(_histories);
    final dxText = serializeDiagnoses(_diagnoses);
    final invText = serializeInvestigations(_investigations);
    final advText = serializeAdvices(_advices);
    final followNotes = _followUp.notes.join('\n');

    final payload = <String, dynamic>{
      'patient_id': _selectedPatientId ?? _editingRx?.patientId,
      'booking_id': _activeBooking?.id ?? _editingRx?.bookingId,
      'chief_complaints': ccText.isNotEmpty ? ccText : null,
      'history': histText.isNotEmpty ? histText : null,
      'vitals': examSerialized.vitals,
      'examinations': examSerialized.examinations.isNotEmpty ? examSerialized.examinations : null,
      'diagnosis': dxText.isNotEmpty ? dxText : null,
      'investigations': invText.isNotEmpty ? invText : null,
      'medicines': _medicines.map((m) {
        final f = formatMedicineDisplay(m);
        return {
          'name': m.generic.isNotEmpty ? '${f.title} (${m.generic})' : f.title,
          'dosage': f.dosage,
          'duration': f.duration,
          'instructions': f.instructions,
        };
      }).toList(),
      'advice': advText.isNotEmpty ? advText : null,
      'follow_up_date': _followUp.date.isNotEmpty ? _followUp.date : null,
      'follow_up_notes': followNotes.isNotEmpty ? followNotes : null,
      'status': mode == 'draft' ? 'draft' : 'final',
      'pad_data': padData.toJson(),
    };

    setState(() => _submitting = true);
    try {
      final repo = ref.read(doctorPortalRepositoryProvider);
      final result = _editingRx != null
          ? await repo.updatePrescription(_editingRx!.id, payload)
          : await repo.createPrescription(payload);

      if (!mounted) return;
      setState(() => _lastSavedRx = result.prescription);
      _showSnack(result.message);
      await _loadPortal(silent: true);

      if (mode == 'print') {
        _openPrintView(result.prescription);
      } else {
        _resetPad(switchToPad: true);
      }
    } on ApiException catch (e) {
      _showSnack(e.firstErrorOrMessage, isError: true);
    } catch (_) {
      _showSnack('Could not save the prescription. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _openPrintView(DoctorPrescription rx) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PrescriptionPrintScreen(
          prescriptionId: rx.id,
          initialPrescription: rx,
          initialDoctor: _portal?.doctor,
          initialSite: _portal?.site,
        ),
      ),
    );
  }

  void _openPrintById(int rxId) {
    DoctorPrescription? found;
    if (_portal != null) {
      for (final p in _portal!.prescriptions) {
        if (p.id == rxId) {
          found = p;
          break;
        }
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PrescriptionPrintScreen(
          prescriptionId: rxId,
          initialPrescription: found,
          initialDoctor: _portal?.doctor,
          initialSite: _portal?.site,
        ),
      ),
    );
  }

  // Modal openers
  void _openPatientPicker() {
    final patients = _portal?.patients ?? const [];
    final searchCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final q = searchCtrl.text.trim().toLowerCase();
          final filtered = q.isEmpty
              ? patients.take(40).toList()
              : patients
                  .where((p) =>
                      p.name.toLowerCase().contains(q) ||
                      p.phone.toLowerCase().contains(q) ||
                      p.patientCode.toLowerCase().contains(q))
                  .take(40)
                  .toList();
          return PickerSheetShell(
            title: 'Select Patient',
            searchPlaceholder: 'Search patient name, phone, ID...',
            searchController: searchCtrl,
            onSearchChanged: (_) => setSheetState(() {}),
            body: filtered.isEmpty
                ? const Center(child: Text('No patients found', style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final p = filtered[i];
                      return ListTile(
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text([
                          p.phone,
                          if (p.ageDisplay != null) p.ageDisplay!,
                          if (p.gender != null && p.gender!.isNotEmpty) p.gender!,
                        ].join(' · ')),
                        trailing: Text(p.patientCode, style: const TextStyle(fontSize: 11, color: kRxBlue, fontWeight: FontWeight.w600)),
                        onTap: () {
                          setState(() {
                            _selectedPatientId = p.id;
                            _activeBooking = null;
                          });
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  void _openTemplatePicker() {
    final searchCtrl = TextEditingController();
    final dbTemplates = (_portal?.templates ?? const [])
        .map((t) => BuiltinPadTemplate(id: 'db-${t.id}', dbId: t.id, name: t.name, padData: t.padData))
        .toList();
    final builtins = buildBuiltinTemplates();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final merged = [...dbTemplates, ...builtins];
          final q = searchCtrl.text.trim().toLowerCase();
          final filtered = q.isEmpty ? merged : merged.where((t) => t.name.toLowerCase().contains(q)).toList();

          return PickerSheetShell(
            title: 'Rx Templates',
            searchPlaceholder: 'Search templates...',
            searchController: searchCtrl,
            onSearchChanged: (_) => setSheetState(() {}),
            body: filtered.isEmpty
                ? const Center(child: Text('No matching template', style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final tpl = filtered[i];
                      final meds = tpl.padData.medicines.map((m) => m.brand).join(', ');
                      return ListTile(
                        title: Row(
                          children: [
                            Expanded(child: Text(tpl.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                            if (tpl.dbId != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: kRxBlueSoft, borderRadius: BorderRadius.circular(4)),
                                child: const Text('Saved', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: kRxBlueDark)),
                              ),
                          ],
                        ),
                        subtitle: meds.isNotEmpty ? Text(meds, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
                        trailing: tpl.dbId != null
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await _deleteTemplate(tpl.dbId!);
                                },
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          _applyTemplate(tpl);
                        },
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  void _openComplaintPicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => ChiefComplaintPickerSheet(
          items: _complaints,
          onChanged: (next) => setState(() => _complaints = next),
        ),
      );

  void _openHistoryPicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => HistoryPickerSheet(
          items: _histories,
          onChanged: (next) => setState(() => _histories = next),
        ),
      );

  void _openExamPicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => OnExaminationsPickerSheet(
          exam: _exam,
          onChanged: (next) => setState(() => _exam = next),
        ),
      );

  void _openDiagnosisPicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => DiagnosisPickerSheet(
          items: _diagnoses,
          onChanged: (next) => setState(() => _diagnoses = next),
        ),
      );

  void _openInvestigationPicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => InvestigationPickerSheet(
          items: _investigations,
          onChanged: (next) => setState(() => _investigations = next),
          onMoveToHistory: _moveInvestigationsToHistory,
        ),
      );

  void _openMedicinePicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => MedicineRxPickerSheet(
          medicines: _medicines,
          onChanged: (next) => setState(() => _medicines = next),
        ),
      );

  void _openAdvicePicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdvicesPickerSheet(
          items: _advices,
          onChanged: (next) => setState(() => _advices = next),
        ),
      );

  void _openFollowUpPicker() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => FollowUpPickerSheet(
          followUp: _followUp,
          onChanged: (next) => setState(() => _followUp = next),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final apptCount = _portal?.appointments.length ?? 0;
    final rxCount = _portal?.prescriptions.length ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F6),
      appBar: AppBar(
        backgroundColor: AppColors.tealDark,
        foregroundColor: Colors.white,
        title: Text(
          _tabIndex == 0
              ? 'Booked Patients'
              : _tabIndex == 1
                  ? 'Digital Rx Pad'
                  : _tabIndex == 2
                      ? 'Prescriptions'
                      : 'Doctor Profile',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.video_call_outlined),
            tooltip: 'WhatsApp video call (any number)',
            onPressed: () => showWhatsAppCallSheet(context, ref, initialPhone: ''),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => _loadPortal(),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile & Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DoctorSettingsScreen(
                  doctor: _portal?.doctor,
                  affiliateSummary: _portal?.affiliateSummary,
                ),
              ),
            ),
          ),
          if (widget.isRootHome)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
              onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _portal == null
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_error != null) ErrorBanner(_error!),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: _loadPortal,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry loading Doctor Portal'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    if (_lastSavedRx != null)
                      Container(
                        width: double.infinity,
                        color: Colors.green.shade50,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, size: 18, color: Colors.green.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Saved ${_lastSavedRx!.prescriptionCode} & linked to patient medical record.',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green.shade900),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openPrintView(_lastSavedRx!),
                              child: const Text('View / Print'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(() => _lastSavedRx = null),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: IndexedStack(
                        index: _tabIndex,
                        children: [
                          _buildBookedPatientsView(_portal!),
                          _buildPrescriptionPadView(_portal!),
                          _buildPrescriptionsHistoryView(_portal!),
                          DoctorProfilePanel(
                            doctor: _portal!.doctor,
                            specialties: _portal!.specialties,
                            affiliateSummary: _portal!.affiliateSummary,
                            onProfileSaved: () => _loadPortal(silent: true),
                            onOpenSecuritySettings: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => DoctorSettingsScreen(
                                  doctor: _portal?.doctor,
                                  affiliateSummary: _portal?.affiliateSummary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: apptCount > 0,
              label: Text('$apptCount'),
              child: const Icon(Icons.people_outline),
            ),
            selectedIcon: Badge(
              isLabelVisible: apptCount > 0,
              label: Text('$apptCount'),
              child: const Icon(Icons.people),
            ),
            label: 'Booked',
          ),
          const NavigationDestination(
            icon: Icon(Icons.medical_information_outlined),
            selectedIcon: Icon(Icons.medical_information),
            label: 'Rx Pad',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: rxCount > 0,
              label: Text('$rxCount'),
              child: const Icon(Icons.description_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: rxCount > 0,
              label: Text('$rxCount'),
              child: const Icon(Icons.description),
            ),
            label: 'History',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // VIEW 1: BOOKED PATIENTS
  // ===========================================================================
  Widget _buildBookedPatientsView(DoctorPortalData portal) {
    final doc = portal.doctor;
    final q = _bookingSearchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? portal.appointments
        : portal.appointments
            .where((a) =>
                a.name.toLowerCase().contains(q) ||
                a.phone.toLowerCase().contains(q) ||
                a.bookingCode.toLowerCase().contains(q) ||
                (a.patient?.name ?? '').toLowerCase().contains(q))
            .toList();

    return RefreshIndicator(
      onRefresh: _loadPortal,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Doctor Profile Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.brand.withOpacity(0.14),
                        backgroundImage: doc.photoUrl != null ? NetworkImage(doc.photoUrl!) : null,
                        child: doc.photoUrl == null
                            ? Text(
                                doctorInitials(doc.name),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brand),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(doc.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            Text(
                              [
                                doc.specialtyName ?? 'Consultant',
                                if (doc.bmdcNumber?.isNotEmpty == true) 'BMDC ${doc.bmdcNumber}',
                              ].join(' · '),
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                            Text(
                              doc.visitingSummary,
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: kRxBlue),
                          onPressed: () => _resetPad(switchToPad: true),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('New Prescription (Rx+)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _tabIndex = 2),
                        icon: const Icon(Icons.history, size: 18),
                        label: Text('Rx (${portal.prescriptions.length})'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (portal.affiliateSummary != null && portal.affiliateSummary!.affiliateCode.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildReferralCard(portal.affiliateSummary!),
          ],
          const SizedBox(height: 12),

          // Search Box
          TextField(
            controller: _bookingSearchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              hintText: 'Search patient name, phone, booking code...',
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: _bookingSearchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _bookingSearchCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Patients Who Booked You (${filtered.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),

          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'No booked patients yet. Once a patient books an appointment with you, they will appear here automatically.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => _resetPad(switchToPad: true),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Open Blank Prescription Pad'),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final appt in filtered) _buildAppointmentCard(appt, portal),
        ],
      ),
    );
  }

  Widget _buildReferralCard(DoctorAffiliateSummary aff) {
    return Card(
      color: const Color(0xFFFFF8F3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.brandLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.card_giftcard, color: AppColors.brand, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Referral ID: ${aff.affiliateCode}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.brandDark),
                  ),
                  Text(
                    'Earned: ৳${aff.totalEarned.toStringAsFixed(0)} · Unpaid: ৳${aff.unpaidBalance.toStringAsFixed(0)} · Dr: ${aff.approvedDoctors}, Nurse: ${aff.approvedNurses}${aff.pendingReferrals > 0 ? ' (${aff.pendingReferrals} pending)' : ''}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 18, color: AppColors.brand),
              tooltip: 'Copy Referral ID',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: aff.affiliateCode));
                _showSnack('Referral ID ${aff.affiliateCode} copied.');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(DoctorAppointment appt, DoctorPortalData portal) {
    final pat = appt.patient;
    final latestSummary = appt.prescriptions.isNotEmpty ? appt.prescriptions.first : null;
    DoctorPrescription? latestFull;
    if (latestSummary != null) {
      for (final p in portal.prescriptions) {
        if (p.id == latestSummary.id) {
          latestFull = p;
          break;
        }
      }
    }

    final displayName = pat?.name ?? appt.name;
    final displayPhone = pat?.phone ?? appt.phone;
    final parsedDate = appt.preferredDate != null ? DateTime.tryParse(appt.preferredDate!) : null;
    final dateLabel = parsedDate != null ? DateFormat('dd MMM yyyy').format(parsedDate) : 'Today';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => latestFull != null ? _openPadForEdit(latestFull) : _openPadForBooking(appt),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: kRxBlueSoft.withOpacity(0.5),
                    child: Text(
                      doctorInitials(displayName),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kRxBlue),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                              child: Text(appt.bookingCode, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                            ),
                            StatusChip(appt.status),
                            if (latestSummary != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: latestSummary.status == 'draft' ? Colors.purple.shade50 : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: latestSummary.status == 'draft' ? Colors.purple.shade200 : Colors.green.shade300,
                                  ),
                                ),
                                child: Text(
                                  latestSummary.status == 'draft'
                                      ? 'Draft (${latestSummary.prescriptionCode})'
                                      : 'Rx Issued (${latestSummary.prescriptionCode})',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: latestSummary.status == 'draft' ? Colors.purple.shade700 : Colors.green.shade800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text('Phone: $displayPhone', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  if (pat?.ageDisplay != null)
                    Text('Age: ${pat!.ageDisplay}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  if (pat?.gender?.isNotEmpty == true)
                    Text('Gender: ${pat!.gender}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: kRxBlue),
                      const SizedBox(width: 4),
                      Text(
                        '$dateLabel${appt.preferredTime?.isNotEmpty == true ? ' · ${appt.preferredTime}' : ''}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
              if (appt.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 4),
                Text(
                  'Note: ${appt.notes}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (displayPhone.isNotEmpty)
                    WhatsAppCallButton(phone: displayPhone, patientName: displayName, roomSeed: appt.bookingCode),
                  if (latestSummary != null)
                    OutlinedButton.icon(
                      onPressed: () => _openPrintById(latestSummary.id),
                      icon: const Icon(Icons.print_outlined, size: 16),
                      label: const Text('Print', style: TextStyle(fontSize: 12)),
                    ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: kRxBlue),
                    onPressed: () => latestFull != null ? _openPadForEdit(latestFull) : _openPadForBooking(appt),
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: Text(
                      latestSummary != null ? 'Edit / Resume Rx' : 'Write Rx',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // VIEW 2: DIGITAL PRESCRIPTION PAD
  // ===========================================================================
  Widget _buildPrescriptionPadView(DoctorPortalData portal) {
    final doc = portal.doctor;
    final examLines = _exam.summaryLines;

    return Column(
      children: [
        // Top Toolbar
        Container(
          width: double.infinity,
          color: const Color(0xFFF7F9FB),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (_activeBooking != null) ...[
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 14, color: kRxBlue),
                    label: Text(_activeBooking!.bookingCode, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    backgroundColor: kRxBlueSoft.withOpacity(0.5),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 6),
                ],
                if (_editingRx != null) ...[
                  Chip(
                    avatar: const Icon(Icons.edit, size: 14, color: Colors.purple),
                    label: Text(
                      '${_editingRx!.prescriptionCode} (${_editingRx!.isDraft ? 'Draft' : 'Final'})',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.purple),
                    ),
                    backgroundColor: Colors.purple.shade50,
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 6),
                ],
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kRxBlue,
                    side: const BorderSide(color: kRxBlue),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => _resetPad(switchToPad: true),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('New Rx+', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 6),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.purple.shade700,
                    side: BorderSide(color: Colors.purple.shade300),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: _submitting ? null : () => _submitPrescription('draft'),
                  icon: const Icon(Icons.save_outlined, size: 16),
                  label: const Text('Save Draft', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 6),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: BorderSide(color: Colors.grey.shade400),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: _openTemplatePicker,
                  icon: const Icon(Icons.library_books_outlined, size: 16),
                  label: const Text('Templates', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),

        // Scrollable White Prescription Sheet
        Expanded(
          child: Container(
            color: Colors.white,
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                // 1. Bilingual Doctor Letterhead
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.grey.shade400)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kRxBlue)),
                      if (doc.qualifications?.isNotEmpty == true)
                        Text(doc.qualifications!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      Text(
                        doc.specialtyName != null
                            ? '${doc.specialtyName} বিশেষজ্ঞ / Specialist'
                            : 'মেডিকেল কনসালটেন্ট / Consultant',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFC92A2A)),
                      ),
                      if (doc.designation?.isNotEmpty == true)
                        Text(doc.designation!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              doc.hospitalOrChamber(portal.site),
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                            ),
                          ),
                          if (doc.bmdcNumber?.isNotEmpty == true)
                            Text(
                              'BMDC: ${doc.bmdcNumber}',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. Patient Strip
                Container(
                  color: const Color(0xFFFAFCFE),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              children: [
                                const Text('Name:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                if (_displayPatientName.isNotEmpty)
                                  Text(
                                    '$_displayPatientName${_selectedPatient?.patientCode != null ? ' (${_selectedPatient!.patientCode})' : ''}',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                  )
                                else
                                  InkWell(
                                    onTap: _openPatientPicker,
                                    child: const Text(
                                      '+ Add Patient',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kRxBlue),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Age: ${_displayPatientAge ?? '—'}${_displayPatientGender.isNotEmpty ? ' / $_displayPatientGender' : ''}   ·   D: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _openPatientPicker,
                        icon: const Icon(Icons.search, size: 16, color: kRxBlue),
                        label: const Text('Patients', style: TextStyle(fontSize: 12, color: kRxBlue)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // Medical Alert Banner
                if (_selectedPatient?.medicalAlerts?.isNotEmpty == true)
                  Container(
                    width: double.infinity,
                    color: Colors.red.shade50,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 18, color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Medical Alert: ${_selectedPatient!.medicalAlerts}',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red.shade800),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                // 3. Clinical Sections (Left Column items from web)
                _PadSection(
                  title: 'Chief Complaints',
                  onAdd: _openComplaintPicker,
                  children: [
                    for (final c in _complaints)
                      _PadBulletRow(
                        text: [
                          c.name,
                          if (c.duration.isNotEmpty) 'for ${c.duration} ${c.unit}' else if (c.unit == 'long time') 'for long time',
                          if (c.note.trim().isNotEmpty) '— ${c.note.trim()}',
                        ].join(' '),
                        onRemove: () => setState(() => _complaints = _complaints.where((x) => x.id != c.id).toList()),
                      ),
                  ],
                ),

                _PadSection(
                  title: 'History',
                  onAdd: _openHistoryPicker,
                  children: [
                    for (final h in _histories)
                      _PadBulletRow(
                        text: [
                          if (h.category != 'General') '[${h.category}]',
                          h.name,
                          if (h.duration.isNotEmpty) 'for ${h.duration} ${h.unit}',
                          if (h.note.trim().isNotEmpty) '— ${h.note.trim()}',
                        ].join(' '),
                        onRemove: () => setState(() => _histories = _histories.where((x) => x.id != h.id).toList()),
                      ),
                  ],
                ),

                _PadSection(
                  title: 'On Examinations (O/E)',
                  onAdd: _openExamPicker,
                  children: [
                    for (final line in examLines)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 3),
                        child: Text('• $line', style: const TextStyle(fontSize: 12)),
                      ),
                  ],
                ),

                _PadSection(
                  title: 'Diagnosis',
                  onAdd: _openDiagnosisPicker,
                  children: [
                    for (final d in _diagnoses)
                      _PadBulletRow(
                        text: [
                          '${d.query ? '? ' : ''}${d.name}',
                          if (d.duration.isNotEmpty) 'for ${d.duration} ${d.unit}',
                          if (d.note.trim().isNotEmpty) '— ${d.note.trim()}',
                        ].join(' '),
                        bold: true,
                        onRemove: () => setState(() => _diagnoses = _diagnoses.where((x) => x.id != d.id).toList()),
                      ),
                  ],
                ),

                _PadSection(
                  title: 'Investigation',
                  onAdd: _openInvestigationPicker,
                  children: [
                    for (final inv in _investigations)
                      _PadBulletRow(
                        text: [
                          inv.name,
                          if (inv.instruction.trim().isNotEmpty) '(${inv.instruction.trim()})',
                          if (inv.result.trim().isNotEmpty) '[${inv.result.trim()}]',
                        ].join(' '),
                        onRemove: () => setState(() => _investigations = _investigations.where((x) => x.id != inv.id).toList()),
                      ),
                  ],
                ),

                const Divider(height: 24),

                // 4. Rx, Medicines
                Row(
                  children: [
                    InkWell(
                      onTap: _openMedicinePicker,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: kRxBlueSoft.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Rx,', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kRxBlueDark)),
                            SizedBox(width: 6),
                            Icon(Icons.add, size: 18, color: kRxBlueDark),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (_medicines.isNotEmpty)
                      Text('${_medicines.length} medicine(s)', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
                const SizedBox(height: 10),
                if (_medicines.isEmpty)
                  InkWell(
                    onTap: _openMedicinePicker,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Tap Rx, + above to search & prescribe medicines (Tablets, Capsules, Injections, Syrups, Creams).',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ),
                  )
                else
                  for (int i = 0; i < _medicines.length; i++)
                    Builder(
                      builder: (_) {
                        final med = _medicines[i];
                        final f = formatMedicineDisplay(med);
                        return InkWell(
                          onTap: _openMedicinePicker,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                                          children: [
                                            TextSpan(text: '${i + 1}. ${f.title} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                                            if (med.generic.isNotEmpty)
                                              TextSpan(
                                                text: '(${med.generic})',
                                                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey.shade600),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Padding(
                                        padding: const EdgeInsets.only(left: 14),
                                        child: Text(
                                          [
                                            f.dosage,
                                            if (f.instructions.isNotEmpty) f.instructions,
                                            if (f.duration.isNotEmpty) '— ${f.duration}',
                                          ].where((s) => s.trim().isNotEmpty).join(' · '),
                                          style: const TextStyle(fontSize: 12, color: Colors.black87),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => setState(() => _medicines = _medicines.where((x) => x.id != med.id).toList()),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                const SizedBox(height: 8),

                // 5. Advices
                _PadSection(
                  title: 'Advices',
                  onAdd: _openAdvicePicker,
                  children: [
                    for (int i = 0; i < _advices.length; i++)
                      _PadBulletRow(
                        text: '${i + 1}. ${_advices[i].text}${_advices[i].note.trim().isNotEmpty ? ' (${_advices[i].note.trim()})' : ''}',
                        showBullet: false,
                        onRemove: () => setState(() => _advices = _advices.where((x) => x.id != _advices[i].id).toList()),
                      ),
                  ],
                ),

                // 6. Follow-up
                _PadSection(
                  title: 'Follow-up',
                  onAdd: _openFollowUpPicker,
                  children: [
                    if (_followUp.date.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 4),
                        child: Text(
                          '• Next Visit Date: ${DateFormat('dd/MM/yyyy').format(DateTime.tryParse(_followUp.date) ?? DateTime.now())}${_followUp.relativeValue.isNotEmpty ? ' (${_followUp.relativeValue} ${_followUp.relativeUnit} পর / after)' : ''}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kRxBlue),
                        ),
                      ),
                    for (final n in _followUp.notes)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 2),
                        child: Text('• $n', style: const TextStyle(fontSize: 12)),
                      ),
                  ],
                ),

                // Chamber & Visiting Hours Footer Strip
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFCFE),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'চেম্বার / Chamber: ${portal.site['site_name'] ?? 'Swasti Health Consultation Center'}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kRxBlue),
                      ),
                      Text(
                        portal.site['address'] ?? doc.hospitalOrChamber(portal.site),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                      ),
                      if (portal.site['phone']?.isNotEmpty == true)
                        Text(
                          'হটলাইন / Hotline: ${portal.site['phone']}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFC92A2A)),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'রোগী দেখার সময় / Visiting Hours: ${doc.visitingSummary}',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        // Bottom 4-Action Bar matching Web
        SafeArea(
          top: false,
          child: Row(
            children: [
              _BottomActionTile(
                color: const Color(0xFFF07D1A),
                icon: Icons.bookmark_add_outlined,
                label: 'Template',
                onTap: _submitting ? null : _saveAsTemplate,
              ),
              _BottomActionTile(
                color: const Color(0xFF1E75BB),
                icon: Icons.save,
                label: _submitting ? 'Saving…' : 'Save',
                onTap: _submitting ? null : () => _submitPrescription('final'),
              ),
              _BottomActionTile(
                color: const Color(0xFF2280CC),
                icon: Icons.send,
                label: 'Send SMS',
                onTap: _submitting ? null : _sendSmsFromPad,
              ),
              _BottomActionTile(
                color: const Color(0xFF1967A8),
                icon: Icons.print,
                label: 'Save & Print',
                onTap: _submitting ? null : () => _submitPrescription('print'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // VIEW 3: PRESCRIPTIONS HISTORY
  // ===========================================================================
  Widget _buildPrescriptionsHistoryView(DoctorPortalData portal) {
    final q = _rxSearchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? portal.prescriptions
        : portal.prescriptions
            .where((rx) =>
                rx.prescriptionCode.toLowerCase().contains(q) ||
                (rx.patient?.name ?? '').toLowerCase().contains(q) ||
                (rx.patient?.phone ?? '').toLowerCase().contains(q) ||
                (rx.diagnosis ?? '').toLowerCase().contains(q))
            .toList();

    return RefreshIndicator(
      onRefresh: _loadPortal,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _rxSearchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    hintText: 'Search Rx code, patient, diagnosis...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _rxSearchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _rxSearchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: kRxBlue),
                onPressed: () => _resetPad(switchToPad: true),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Rx'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Submitted & Draft Prescriptions (${filtered.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),

          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No prescriptions written yet. Open Booked Patients or tap New Rx to create one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              ),
            )
          else
            for (final rx in filtered) _buildPrescriptionHistoryCard(rx),
        ],
      ),
    );
  }

  Widget _buildPrescriptionHistoryCard(DoctorPrescription rx) {
    final parsed = DateTime.tryParse(rx.createdAt);
    final dateStr = parsed != null ? DateFormat('MMM d, yyyy').format(parsed) : rx.createdAt;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  rx.prescriptionCode,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: kRxBlue),
                ),
                const SizedBox(width: 8),
                if (rx.isDraft)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(6)),
                    child: Text('Draft', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple.shade700)),
                  ),
                const Spacer(),
                Text(dateStr, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              rx.patient?.name ?? '—',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            if (rx.patient != null)
              Text(
                '${rx.patient!.patientCode} · ${rx.patient!.phone}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            const SizedBox(height: 6),
            Text(
              rx.diagnosis?.isNotEmpty == true ? rx.diagnosis! : 'General Consultation',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            if (rx.medicines.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final m in rx.medicines)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: kRxBlueSoft.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${m.name}${m.dosage.isNotEmpty ? ' (${m.dosage})' : ''}',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: kRxBlueDark),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kRxBlue,
                    side: const BorderSide(color: kRxBlue),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => _openPadForEdit(rx),
                  icon: const Icon(Icons.edit, size: 14),
                  label: Text(rx.isDraft ? 'Resume Draft' : 'Edit', style: const TextStyle(fontSize: 11)),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => _sendSmsForPrescription(rx.id),
                  icon: const Icon(Icons.send, size: 14),
                  label: const Text('SMS', style: TextStyle(fontSize: 11)),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.tealDark,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => _openPrintView(rx),
                  icon: const Icon(Icons.print, size: 14),
                  label: const Text('Print', style: TextStyle(fontSize: 11)),
                ),
                if (rx.isDraft)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    tooltip: 'Delete draft',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _deleteDraftPrescription(rx),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PadSection extends StatelessWidget {
  final String title;
  final VoidCallback onAdd;
  final List<Widget> children;

  const _PadSection({required this.title, required this.onAdd, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(width: 6),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: kRxBlueSoft.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Icon(Icons.add, size: 15, color: kRxBlueDark),
                  ),
                ],
              ),
            ),
          ),
          if (children.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...children,
          ],
        ],
      ),
    );
  }
}

class _PadBulletRow extends StatelessWidget {
  final String text;
  final bool bold;
  final bool showBullet;
  final VoidCallback onRemove;

  const _PadBulletRow({
    required this.text,
    this.bold = false,
    this.showBullet = true,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${showBullet ? '• ' : ''}$text',
                style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.w600 : FontWeight.normal),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _BottomActionTile extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _BottomActionTile({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: onTap == null ? color.withOpacity(0.6) : color,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: Colors.white),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
