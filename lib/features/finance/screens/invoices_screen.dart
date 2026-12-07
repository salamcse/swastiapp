import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/invoice.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../invoice_repository.dart';

class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  late final PagedListController<Invoice> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(invoiceRepositoryProvider);
    _controller = PagedListController<Invoice>(fetchPage: repo.list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await context.push<bool>('/finance/invoices/new');
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: PagedListView<Invoice>(
        controller: _controller,
        emptyMessage: 'No invoices.',
        itemBuilder: (context, invoice) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(invoice.invoiceNumber),
            subtitle: Text('${invoice.patient?.name ?? 'Patient #${invoice.patientId}'} · Total ${invoice.totalAmount.toStringAsFixed(2)}'),
            trailing: StatusChip(invoice.status),
            onTap: () => context.push('/finance/invoices/${invoice.id}'),
          ),
        ),
      ),
    );
  }
}
