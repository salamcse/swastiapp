import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/invoice.dart';
import '../../../models/payment.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../invoice_repository.dart';
import '../payment_repository.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  late final PagedListController<Payment> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(paymentRepositoryProvider);
    _controller = PagedListController<Payment>(fetchPage: repo.list);
  }

  Future<void> _openCreateSheet() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _PaymentFormSheet(),
    );
    if (created == true) _controller.refresh();
  }

  Future<void> _reverse(Payment payment) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reverse payment'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Reason')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Confirm')),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;
    try {
      final updated = await ref.read(paymentRepositoryProvider).reverse(payment.id, reason);
      _controller.replaceItem((p) => p.id == updated.id, updated);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      floatingActionButton: FloatingActionButton(onPressed: _openCreateSheet, child: const Icon(Icons.add)),
      body: PagedListView<Payment>(
        controller: _controller,
        emptyMessage: 'No payments.',
        itemBuilder: (context, payment) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text('${payment.paymentMethod} · ${payment.amount.toStringAsFixed(2)}'),
            subtitle: Text(payment.paymentReference),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(payment.status),
                if (payment.status == 'completed')
                  IconButton(icon: const Icon(Icons.undo, size: 18), onPressed: () => _reverse(payment)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentFormSheet extends ConsumerStatefulWidget {
  const _PaymentFormSheet();

  @override
  ConsumerState<_PaymentFormSheet> createState() => _PaymentFormSheetState();
}

class _PaymentFormSheetState extends ConsumerState<_PaymentFormSheet> {
  Invoice? _invoice;
  final _amount = TextEditingController();
  final _transactionReference = TextEditingController();
  String _method = Payment.methods.first;
  bool _isLoading = false;
  String? _error;

  Future<void> _pickInvoice() async {
    final repo = ref.read(invoiceRepositoryProvider);
    final result = await repo.list(page: 1);
    if (!mounted) return;
    final invoice = await showDialog<Invoice>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select invoice'),
        children: result.items
            .map((inv) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, inv),
                  child: Text('${inv.invoiceNumber} — due ${inv.dueAmount.toStringAsFixed(2)}'),
                ))
            .toList(),
      ),
    );
    if (invoice != null) setState(() => _invoice = invoice);
  }

  Future<void> _submit() async {
    if (_invoice == null || _amount.text.isEmpty) {
      setState(() => _error = 'Select an invoice and enter an amount.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(paymentRepositoryProvider).create({
        'invoice_id': _invoice!.id,
        'amount': double.tryParse(_amount.text) ?? 0,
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
            Text('Record payment', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_invoice?.invoiceNumber ?? 'Select invoice *'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickInvoice,
            ),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _method,
              decoration: const InputDecoration(labelText: 'Method', border: OutlineInputBorder()),
              items: Payment.methods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _method = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _transactionReference,
              decoration: const InputDecoration(labelText: 'Transaction reference', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: 'Record payment'),
          ],
        ),
      ),
    );
  }
}
