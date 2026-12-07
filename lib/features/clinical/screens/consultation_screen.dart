import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/consultation.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../consultation_repository.dart';

class ConsultationScreen extends ConsumerStatefulWidget {
  const ConsultationScreen({super.key});

  @override
  ConsumerState<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends ConsumerState<ConsultationScreen> {
  late final PagedListController<Consultation> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(consultationRepositoryProvider);
    _controller = PagedListController<Consultation>(fetchPage: repo.list);
  }

  Future<void> _openEditor(Consultation consultation) async {
    final updated = await showModalBottomSheet<Consultation>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ConsultationEditorSheet(consultation: consultation),
    );
    if (updated != null) _controller.replaceItem((c) => c.id == updated.id, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultations')),
      body: PagedListView<Consultation>(
        controller: _controller,
        emptyMessage: 'No consultations.',
        itemBuilder: (context, consultation) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text('Booking #${consultation.bookingId}'),
            subtitle: Text(consultation.scheduledAt ?? 'Not scheduled'),
            trailing: StatusChip(consultation.status),
            onTap: () => _openEditor(consultation),
          ),
        ),
      ),
    );
  }
}

class _ConsultationEditorSheet extends ConsumerStatefulWidget {
  final Consultation consultation;
  const _ConsultationEditorSheet({required this.consultation});

  @override
  ConsumerState<_ConsultationEditorSheet> createState() => _ConsultationEditorSheetState();
}

class _ConsultationEditorSheetState extends ConsumerState<_ConsultationEditorSheet> {
  late String _status = widget.consultation.status;
  late final _clinicalNotes = TextEditingController(text: widget.consultation.clinicalNotes);
  late final _assessment = TextEditingController(text: widget.consultation.assessment);
  late final _advice = TextEditingController(text: widget.consultation.advice);
  bool _isLoading = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final updated = await ref.read(consultationRepositoryProvider).update(widget.consultation.id, {
        'status': _status,
        if (_clinicalNotes.text.isNotEmpty) 'clinical_notes': _clinicalNotes.text.trim(),
        if (_assessment.text.isNotEmpty) 'assessment': _assessment.text.trim(),
        if (_advice.text.isNotEmpty) 'advice': _advice.text.trim(),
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
            Text('Update consultation', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
              items: Consultation.statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _clinicalNotes,
              decoration: const InputDecoration(labelText: 'Clinical notes', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _assessment,
              decoration: const InputDecoration(labelText: 'Assessment', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(controller: _advice, decoration: const InputDecoration(labelText: 'Advice', border: OutlineInputBorder()), maxLines: 2),
            const SizedBox(height: 16),
            LoadingButton(isLoading: _isLoading, onPressed: _save, label: 'Save'),
          ],
        ),
      ),
    );
  }
}
