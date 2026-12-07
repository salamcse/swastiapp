import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/expense.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../expense_repository.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  late final PagedListController<Expense> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(expenseRepositoryProvider);
    _controller = PagedListController<Expense>(fetchPage: repo.list);
  }

  Future<void> _approve(Expense expense) async {
    try {
      final updated = await ref.read(expenseRepositoryProvider).approve(expense.id);
      _controller.replaceItem((e) => e.id == updated.id, updated);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (context) => const _ExpenseFormSheet(),
          );
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: PagedListView<Expense>(
        controller: _controller,
        emptyMessage: 'No expenses.',
        itemBuilder: (context, expense) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text('${expense.category ?? 'Expense'} · ${expense.amount.toStringAsFixed(2)}'),
            subtitle: Text('${expense.expenseNumber} · ${expense.expenseDate}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(expense.approvalStatus),
                if (expense.approvalStatus == 'pending')
                  IconButton(icon: const Icon(Icons.check, size: 18), onPressed: () => _approve(expense)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpenseFormSheet extends ConsumerStatefulWidget {
  const _ExpenseFormSheet();

  @override
  ConsumerState<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends ConsumerState<_ExpenseFormSheet> {
  final _categoryId = TextEditingController();
  final _expenseDate = TextEditingController();
  final _amount = TextEditingController();
  final _vendor = TextEditingController();
  final _description = TextEditingController();
  String _method = Expense.paymentMethods.first;
  bool _isLoading = false;
  String? _error;

  Future<void> _submit() async {
    if (_categoryId.text.isEmpty || _expenseDate.text.isEmpty || _amount.text.isEmpty) {
      setState(() => _error = 'Category ID, date and amount are required.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(expenseRepositoryProvider).create({
        'expense_category_id': int.tryParse(_categoryId.text) ?? 0,
        'expense_date': _expenseDate.text.trim(),
        'amount': double.tryParse(_amount.text) ?? 0,
        'payment_method': _method,
        if (_vendor.text.isNotEmpty) 'vendor': _vendor.text.trim(),
        if (_description.text.isNotEmpty) 'description': _description.text.trim(),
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
            Text('New expense', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            TextField(
              controller: _categoryId,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Expense category ID *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _expenseDate,
              decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD) *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _method,
              decoration: const InputDecoration(labelText: 'Payment method', border: OutlineInputBorder()),
              items: Expense.paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _method = v!),
            ),
            const SizedBox(height: 12),
            TextField(controller: _vendor, decoration: const InputDecoration(labelText: 'Vendor', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            LoadingButton(isLoading: _isLoading, onPressed: _submit, label: 'Create expense'),
          ],
        ),
      ),
    );
  }
}
