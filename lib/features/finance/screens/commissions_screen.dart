import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/commission.dart';
import '../../../models/provider.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../../providers_admin/provider_repository.dart';
import '../commission_repository.dart';

class CommissionsScreen extends ConsumerStatefulWidget {
  const CommissionsScreen({super.key});

  @override
  ConsumerState<CommissionsScreen> createState() => _CommissionsScreenState();
}

class _CommissionsScreenState extends ConsumerState<CommissionsScreen> {
  late final PagedListController<ProviderCommission> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(commissionRepositoryProvider);
    _controller = PagedListController<ProviderCommission>(fetchPage: repo.list);
  }

  Future<void> _approve(ProviderCommission commission) async {
    try {
      final updated = await ref.read(commissionRepositoryProvider).approve(commission.id);
      _controller.replaceItem((c) => c.id == updated.id, updated);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Commissions')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (context) => const _CommissionFormSheet(),
          );
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: PagedListView<ProviderCommission>(
        controller: _controller,
        emptyMessage: 'No commissions.',
        itemBuilder: (context, commission) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(commission.provider?.name ?? 'Provider #${commission.providerId}'),
            subtitle: Text('${commission.commissionType} · payable ${commission.payableAmount.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(commission.approvalStatus),
                if (commission.approvalStatus == 'pending')
                  IconButton(icon: const Icon(Icons.check, size: 18), onPressed: () => _approve(commission)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CommissionFormSheet extends ConsumerStatefulWidget {
  const _CommissionFormSheet();

  @override
  ConsumerState<_CommissionFormSheet> createState() => _CommissionFormSheetState();
}

class _CommissionFormSheetState extends ConsumerState<_CommissionFormSheet> {
  ServiceProvider? _provider;
  final _amount = TextEditingController();
  final _adjustment = TextEditingController();
  String _type = ProviderCommission.types.first;
  bool _isLoading = false;
  String? _error;

  Future<void> _pickProvider() async {
    final repo = ref.read(providerRepositoryProvider);
    final result = await repo.list(page: 1);
    if (!mounted) return;
    final provider = await showDialog<ServiceProvider>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select provider'),
        children: result.items.map((p) => SimpleDialogOption(onPressed: () => Navigator.pop(context, p), child: Text(p.name))).toList(),
      ),
    );
    if (provider != null) setState(() => _provider = provider);
  }

  Future<void> _submit() async {
    if (_provider == null || _amount.text.isEmpty) {
      setState(() => _error = 'Select a provider and enter a commission amount.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(commissionRepositoryProvider).create({
        'provider_id': _provider!.id,
        'commission_type': _type,
        'commission_amount': double.tryParse(_amount.text) ?? 0,
        if (_adjustment.text.isNotEmpty) 'adjustment_amount': double.tryParse(_adjustment.text) ?? 0,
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
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Log commission', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_provider?.name ?? 'Select provider *'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickProvider,
            ),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
              items: ProviderCommission.types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Commission amount *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _adjustment,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Adjustment amount', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: 'Save commission'),
          ],
        ),
      ),
    );
  }
}
