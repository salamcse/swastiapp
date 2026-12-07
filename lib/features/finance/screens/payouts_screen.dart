import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/payment.dart';
import '../../../models/payout.dart';
import '../../../models/provider.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../../providers_admin/provider_repository.dart';
import '../payout_repository.dart';

class PayoutsScreen extends ConsumerStatefulWidget {
  const PayoutsScreen({super.key});

  @override
  ConsumerState<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends ConsumerState<PayoutsScreen> {
  late final PagedListController<ProviderPayout> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(payoutRepositoryProvider);
    _controller = PagedListController<ProviderPayout>(fetchPage: repo.list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payouts')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (context) => const _PayoutFormSheet(),
          );
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: PagedListView<ProviderPayout>(
        controller: _controller,
        emptyMessage: 'No payouts yet.',
        itemBuilder: (context, payout) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(payout.provider?.name ?? 'Provider #${payout.providerId}'),
            subtitle: Text('${payout.payoutPeriod} · ${payout.totalAmount.toStringAsFixed(2)}'),
            trailing: StatusChip(payout.payoutStatus),
          ),
        ),
      ),
    );
  }
}

class _PayoutFormSheet extends ConsumerStatefulWidget {
  const _PayoutFormSheet();

  @override
  ConsumerState<_PayoutFormSheet> createState() => _PayoutFormSheetState();
}

class _PayoutFormSheetState extends ConsumerState<_PayoutFormSheet> {
  ServiceProvider? _provider;
  final _period = TextEditingController();
  final _transactionReference = TextEditingController();
  String _method = Payment.methods.first;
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
    if (_provider == null || _period.text.isEmpty) {
      setState(() => _error = 'Select a provider and enter the payout period.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(payoutRepositoryProvider).create({
        'provider_id': _provider!.id,
        'payout_period': _period.text.trim(),
        'payment_method': _method,
        if (_transactionReference.text.isNotEmpty) 'transaction_reference': _transactionReference.text.trim(),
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
            Text('Process payout', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_provider?.name ?? 'Select provider *'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickProvider,
            ),
            TextField(
              controller: _period,
              decoration: const InputDecoration(labelText: 'Payout period (e.g. 2026-11) *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _method,
              decoration: const InputDecoration(labelText: 'Payment method', border: OutlineInputBorder()),
              items: Payment.methods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _method = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _transactionReference,
              decoration: const InputDecoration(labelText: 'Transaction reference', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: 'Process payout'),
          ],
        ),
      ),
    );
  }
}
