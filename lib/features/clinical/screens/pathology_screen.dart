import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/pathology_order.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../pathology_repository.dart';

class PathologyScreen extends ConsumerStatefulWidget {
  const PathologyScreen({super.key});

  @override
  ConsumerState<PathologyScreen> createState() => _PathologyScreenState();
}

class _PathologyScreenState extends ConsumerState<PathologyScreen> {
  late final PagedListController<PathologyOrder> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(pathologyRepositoryProvider);
    _controller = PagedListController<PathologyOrder>(fetchPage: repo.list);
  }

  Future<void> _openEditor(PathologyOrder order) async {
    final updated = await showModalBottomSheet<PathologyOrder>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _PathologyEditorSheet(order: order),
    );
    if (updated != null) _controller.replaceItem((o) => o.id == updated.id, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pathology')),
      body: PagedListView<PathologyOrder>(
        controller: _controller,
        emptyMessage: 'No pathology orders.',
        itemBuilder: (context, order) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(order.testName ?? 'Booking #${order.bookingId}'),
            subtitle: Text(order.sampleId ?? 'No sample ID yet'),
            trailing: StatusChip(order.stage),
            onTap: () => _openEditor(order),
          ),
        ),
      ),
    );
  }
}

class _PathologyEditorSheet extends ConsumerStatefulWidget {
  final PathologyOrder order;
  const _PathologyEditorSheet({required this.order});

  @override
  ConsumerState<_PathologyEditorSheet> createState() => _PathologyEditorSheetState();
}

class _PathologyEditorSheetState extends ConsumerState<_PathologyEditorSheet> {
  late String _stage = widget.order.stage;
  late final _sampleId = TextEditingController(text: widget.order.sampleId);
  late final _sampleType = TextEditingController(text: widget.order.sampleType);
  late final _sampleCondition = TextEditingController(text: widget.order.sampleCondition);
  late final _rejectionReason = TextEditingController(text: widget.order.rejectionReason);
  bool _isLoading = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final updated = await ref.read(pathologyRepositoryProvider).update(widget.order.id, {
        'stage': _stage,
        if (_sampleId.text.isNotEmpty) 'sample_id': _sampleId.text.trim(),
        if (_sampleType.text.isNotEmpty) 'sample_type': _sampleType.text.trim(),
        if (_sampleCondition.text.isNotEmpty) 'sample_condition': _sampleCondition.text.trim(),
        if (_rejectionReason.text.isNotEmpty) 'rejection_reason': _rejectionReason.text.trim(),
      });
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runReportAction(Future<PathologyOrder> Function() action) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final updated = await action();
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(pathologyRepositoryProvider);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Update order', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            DropdownButtonFormField<String>(
              value: _stage,
              decoration: const InputDecoration(labelText: 'Stage', border: OutlineInputBorder()),
              items: PathologyOrder.stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _stage = v!),
            ),
            const SizedBox(height: 12),
            TextField(controller: _sampleId, decoration: const InputDecoration(labelText: 'Sample ID', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _sampleType, decoration: const InputDecoration(labelText: 'Sample type', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
              controller: _sampleCondition,
              decoration: const InputDecoration(labelText: 'Sample condition', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rejectionReason,
              decoration: const InputDecoration(labelText: 'Rejection reason', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            LoadingButton(isLoading: _isLoading, onPressed: _save, label: 'Save'),
            if (widget.order.reportVerificationStatus != 'verified') ...[
              const SizedBox(height: 8),
              LoadingButton(
                isLoading: _isLoading,
                filled: false,
                label: 'Verify report',
                onPressed: () => _runReportAction(() => repo.verifyReport(widget.order.id)),
              ),
            ],
            if (widget.order.reportVerificationStatus == 'verified') ...[
              const SizedBox(height: 8),
              LoadingButton(
                isLoading: _isLoading,
                filled: false,
                label: 'Deliver report',
                onPressed: () => _runReportAction(() => repo.deliverReport(widget.order.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
