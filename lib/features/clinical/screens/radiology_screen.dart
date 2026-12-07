import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/radiology_order.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../radiology_repository.dart';

class RadiologyScreen extends ConsumerStatefulWidget {
  const RadiologyScreen({super.key});

  @override
  ConsumerState<RadiologyScreen> createState() => _RadiologyScreenState();
}

class _RadiologyScreenState extends ConsumerState<RadiologyScreen> {
  late final PagedListController<RadiologyOrder> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(radiologyRepositoryProvider);
    _controller = PagedListController<RadiologyOrder>(fetchPage: repo.list);
  }

  Future<void> _openEditor(RadiologyOrder order) async {
    final updated = await showModalBottomSheet<RadiologyOrder>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RadiologyEditorSheet(order: order),
    );
    if (updated != null) _controller.replaceItem((o) => o.id == updated.id, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Radiology')),
      body: PagedListView<RadiologyOrder>(
        controller: _controller,
        emptyMessage: 'No radiology orders.',
        itemBuilder: (context, order) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(order.serviceType.toUpperCase()),
            subtitle: Text('Booking #${order.bookingId}'),
            trailing: StatusChip(order.stage),
            onTap: () => _openEditor(order),
          ),
        ),
      ),
    );
  }
}

class _RadiologyEditorSheet extends ConsumerStatefulWidget {
  final RadiologyOrder order;
  const _RadiologyEditorSheet({required this.order});

  @override
  ConsumerState<_RadiologyEditorSheet> createState() => _RadiologyEditorSheetState();
}

class _RadiologyEditorSheetState extends ConsumerState<_RadiologyEditorSheet> {
  late String _stage = widget.order.stage;
  late final _instructions = TextEditingController(text: widget.order.preparationInstructions);
  bool _isLoading = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final updated = await ref.read(radiologyRepositoryProvider).update(widget.order.id, {
        'stage': _stage,
        if (_instructions.text.isNotEmpty) 'preparation_instructions': _instructions.text.trim(),
      });
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runReportAction(Future<RadiologyOrder> Function() action) async {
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
    final repo = ref.read(radiologyRepositoryProvider);
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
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
              items: RadiologyOrder.stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _stage = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _instructions,
              decoration: const InputDecoration(labelText: 'Preparation instructions', border: OutlineInputBorder()),
              maxLines: 2,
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
