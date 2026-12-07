import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../models/finance_summary.dart';
import '../../../widgets/error_banner.dart';
import '../finance_report_repository.dart';

class FinanceReportsScreen extends ConsumerStatefulWidget {
  const FinanceReportsScreen({super.key});

  @override
  ConsumerState<FinanceReportsScreen> createState() => _FinanceReportsScreenState();
}

class _FinanceReportsScreenState extends ConsumerState<FinanceReportsScreen> {
  FinanceSummary? _summary;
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
      final summary = await ref.read(financeReportRepositoryProvider).fetch();
      setState(() => _summary = summary);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(title: const Text('Finance Reports')), body: const Center(child: CircularProgressIndicator()));
    }
    if (_summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Finance Reports')),
        body: Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error ?? 'Failed to load')),
      );
    }
    final s = _summary!;
    return Scaffold(
      appBar: AppBar(title: const Text('Finance Reports')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                _metricCard('Total income', s.totalIncome, Colors.green),
                _metricCard('Total expenses', s.totalExpenses, Colors.red),
                _metricCard('Net profit', s.netProfit, AppColors.teal),
                _metricCard('Outstanding receivables', s.outstandingReceivables, AppColors.gold),
                _metricCard('Provider payables', s.providerPayables, AppColors.gold),
                _metricCard('Lab partner payables', s.labPartnerPayables, AppColors.gold),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today\'s collection', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('Total: ${s.dailyCollectionTotal.toStringAsFixed(2)} (${s.dailyCollectionCount} transactions)'),
                    const SizedBox(height: 8),
                    ...s.dailyByMethod.map((m) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(m.label.isNotEmpty ? m.label : m.key),
                              Text('${m.amount.toStringAsFixed(2)} (${m.count})'),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Balance sheet', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _kv('Total assets', s.totalAssets),
                    _kv('Total liabilities', s.totalLiabilities),
                    _kv('Total equity', s.totalEquity),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profit & loss', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _kv('Total revenue', s.totalRevenue),
                    _kv('Total expense', s.totalExpense),
                    _kv('Net income', s.netIncome),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cash flow', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _kv('Operating inflow', s.operatingInflow),
                    _kv('Operating outflow', s.operatingOutflow),
                    _kv('Net cash flow', s.netCashFlow),
                    _kv('Cash in hand', s.cashInHand),
                    _kv('Bank balance', s.bankBalance),
                  ],
                ),
              ),
            ),
            if (s.trialBalance.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Trial balance', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Code')),
                    DataColumn(label: Text('Account')),
                    DataColumn(label: Text('Debit')),
                    DataColumn(label: Text('Credit')),
                    DataColumn(label: Text('Balance')),
                  ],
                  rows: s.trialBalance
                      .map((r) => DataRow(cells: [
                            DataCell(Text(r.code)),
                            DataCell(Text(r.name)),
                            DataCell(Text(r.debit.toStringAsFixed(2))),
                            DataCell(Text(r.credit.toStringAsFixed(2))),
                            DataCell(Text(r.balance.toStringAsFixed(2))),
                          ]))
                      .toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _metricCard(String label, double value, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 6),
              Text(value.toStringAsFixed(2), style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );

  Widget _kv(String label, double value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(value.toStringAsFixed(2))],
        ),
      );
}
