import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/invoice.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/status_chip.dart';
import '../invoice_repository.dart';

class InvoiceDetailScreen extends ConsumerStatefulWidget {
  final int invoiceId;
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  ConsumerState<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends ConsumerState<InvoiceDetailScreen> {
  Invoice? _invoice;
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
    try {
      final invoice = await ref.read(invoiceRepositoryProvider).show(widget.invoiceId);
      setState(() => _invoice = invoice);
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
    if (_invoice == null) {
      return Scaffold(appBar: AppBar(), body: Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error ?? 'Not found')));
    }
    final invoice = _invoice!;
    return Scaffold(
      appBar: AppBar(title: Text(invoice.invoiceNumber)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StatusChip(invoice.status),
            const Divider(height: 24),
            _row('Patient', invoice.patient?.name ?? 'Patient #${invoice.patientId}'),
            _row('Issue date', invoice.issueDate),
            _row('Subtotal', invoice.subtotal.toStringAsFixed(2)),
            _row('Discount', invoice.discount.toStringAsFixed(2)),
            _row('Tax', invoice.taxAmount.toStringAsFixed(2)),
            _row('Total', invoice.totalAmount.toStringAsFixed(2)),
            _row('Paid', invoice.paidAmount.toStringAsFixed(2)),
            _row('Due', invoice.dueAmount.toStringAsFixed(2)),
            if (invoice.payments.isNotEmpty) ...[
              const Divider(height: 24),
              Text('Payments', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...invoice.payments.map((p) => Card(
                    child: ListTile(
                      title: Text('${p.paymentMethod} · ${p.amount.toStringAsFixed(2)}'),
                      subtitle: Text(p.paymentReference),
                      trailing: StatusChip(p.status),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
