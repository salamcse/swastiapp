import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/nursing_visit.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../nursing_repository.dart';

class NursingScreen extends ConsumerStatefulWidget {
  const NursingScreen({super.key});

  @override
  ConsumerState<NursingScreen> createState() => _NursingScreenState();
}

class _NursingScreenState extends ConsumerState<NursingScreen> {
  late final PagedListController<NursingVisit> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(nursingRepositoryProvider);
    _controller = PagedListController<NursingVisit>(fetchPage: repo.list);
  }

  Future<void> _openEditor(NursingVisit visit) async {
    final updated = await showModalBottomSheet<NursingVisit>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _NursingEditorSheet(visit: visit),
    );
    if (updated != null) _controller.replaceItem((v) => v.id == updated.id, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nursing')),
      body: PagedListView<NursingVisit>(
        controller: _controller,
        emptyMessage: 'No nursing visits.',
        itemBuilder: (context, visit) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(visit.serviceType.replaceAll('_', ' ')),
            subtitle: Text('Booking #${visit.bookingId}'),
            trailing: StatusChip(visit.stage),
            onTap: () => _openEditor(visit),
          ),
        ),
      ),
    );
  }
}

class _NursingEditorSheet extends ConsumerStatefulWidget {
  final NursingVisit visit;
  const _NursingEditorSheet({required this.visit});

  @override
  ConsumerState<_NursingEditorSheet> createState() => _NursingEditorSheetState();
}

class _NursingEditorSheetState extends ConsumerState<_NursingEditorSheet> {
  late String _stage = widget.visit.stage;
  late final _notes = TextEditingController(text: widget.visit.notes);
  late final _incident = TextEditingController(text: widget.visit.incidentRecord);
  late bool _patientConfirmation = widget.visit.patientConfirmation ?? false;
  bool _isLoading = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final updated = await ref.read(nursingRepositoryProvider).update(widget.visit.id, {
        'stage': _stage,
        if (_notes.text.isNotEmpty) 'notes': _notes.text.trim(),
        if (_incident.text.isNotEmpty) 'incident_record': _incident.text.trim(),
        'patient_confirmation': _patientConfirmation,
      });
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Update visit', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            DropdownButtonFormField<String>(
              value: _stage,
              decoration: const InputDecoration(labelText: 'Stage', border: OutlineInputBorder()),
              items: NursingVisit.stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _stage = v!),
            ),
            const SizedBox(height: 12),
            TextField(controller: _notes, decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()), maxLines: 2),
            const SizedBox(height: 12),
            TextField(
              controller: _incident,
              decoration: const InputDecoration(labelText: 'Incident record', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Patient confirmation received'),
              value: _patientConfirmation,
              onChanged: (v) => setState(() => _patientConfirmation = v),
            ),
            const SizedBox(height: 8),
            LoadingButton(isLoading: _isLoading, onPressed: _save, label: 'Save'),
          ],
        ),
      ),
    );
  }
}
