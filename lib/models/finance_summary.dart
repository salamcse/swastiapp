import '../core/paginated.dart';

class LedgerRow {
  final int id;
  final String code;
  final String name;
  final String type;
  final double debit;
  final double credit;
  final double balance;

  LedgerRow({required this.id, required this.code, required this.name, required this.type, required this.debit, required this.credit, required this.balance});

  factory LedgerRow.fromJson(Map<String, dynamic> json) => LedgerRow(
        id: json['id'] as int,
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        debit: parseMoney(json['debit']),
        credit: parseMoney(json['credit']),
        balance: parseMoney(json['balance']),
      );
}

class CollectionBreakdown {
  final String key;
  final String label;
  final int count;
  final double amount;

  CollectionBreakdown({required this.key, required this.label, required this.count, required this.amount});

  factory CollectionBreakdown.fromJson(Map<String, dynamic> json) => CollectionBreakdown(
        key: (json['method'] ?? json['receiver'] ?? '').toString(),
        label: (json['label'] ?? json['receiver'] ?? json['method'] ?? '').toString(),
        count: json['count'] as int? ?? 0,
        amount: parseMoney(json['amount']),
      );
}

class FinanceSummary {
  final double totalIncome;
  final double totalExpenses;
  final double totalRefunds;
  final double netProfit;
  final double outstandingReceivables;
  final double providerPayables;
  final double labPartnerPayables;
  final double ledgerTotalDebits;
  final double ledgerTotalCredits;
  final bool ledgerBalanced;
  final Map<String, double> approvalLimits;
  final double dailyCollectionTotal;
  final int dailyCollectionCount;
  final List<CollectionBreakdown> dailyByMethod;
  final List<CollectionBreakdown> dailyByReceiver;
  final List<LedgerRow> trialBalance;
  final double totalAssets;
  final double totalLiabilities;
  final double totalEquity;
  final double totalRevenue;
  final double totalExpense;
  final double netIncome;
  final double operatingInflow;
  final double operatingOutflow;
  final double netCashFlow;
  final double cashInHand;
  final double bankBalance;

  FinanceSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalRefunds,
    required this.netProfit,
    required this.outstandingReceivables,
    required this.providerPayables,
    required this.labPartnerPayables,
    required this.ledgerTotalDebits,
    required this.ledgerTotalCredits,
    required this.ledgerBalanced,
    required this.approvalLimits,
    required this.dailyCollectionTotal,
    required this.dailyCollectionCount,
    required this.dailyByMethod,
    required this.dailyByReceiver,
    required this.trialBalance,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.totalEquity,
    required this.totalRevenue,
    required this.totalExpense,
    required this.netIncome,
    required this.operatingInflow,
    required this.operatingOutflow,
    required this.netCashFlow,
    required this.cashInHand,
    required this.bankBalance,
  });

  factory FinanceSummary.fromJson(Map<String, dynamic> json) {
    final daily = json['daily_collection'] as Map<String, dynamic>? ?? const {};
    final balanceSheet = json['balance_sheet'] as Map<String, dynamic>? ?? const {};
    final pnl = json['profit_and_loss'] as Map<String, dynamic>? ?? const {};
    final cashFlow = json['cash_flow'] as Map<String, dynamic>? ?? const {};
    final approvalLimitsRaw = json['approval_limits'] as Map<String, dynamic>? ?? const {};

    return FinanceSummary(
      totalIncome: parseMoney(json['total_income']),
      totalExpenses: parseMoney(json['total_expenses']),
      totalRefunds: parseMoney(json['total_refunds']),
      netProfit: parseMoney(json['net_profit']),
      outstandingReceivables: parseMoney(json['outstanding_receivables']),
      providerPayables: parseMoney(json['provider_payables']),
      labPartnerPayables: parseMoney(json['lab_partner_payables']),
      ledgerTotalDebits: parseMoney(json['ledger_total_debits']),
      ledgerTotalCredits: parseMoney(json['ledger_total_credits']),
      ledgerBalanced: json['ledger_balanced'] as bool? ?? false,
      approvalLimits: approvalLimitsRaw.map((k, v) => MapEntry(k, parseMoney(v))),
      dailyCollectionTotal: parseMoney(daily['total']),
      dailyCollectionCount: daily['count'] as int? ?? 0,
      dailyByMethod: (daily['by_method'] as List? ?? []).map((e) => CollectionBreakdown.fromJson(e as Map<String, dynamic>)).toList(),
      dailyByReceiver: (daily['by_receiver'] as List? ?? []).map((e) => CollectionBreakdown.fromJson(e as Map<String, dynamic>)).toList(),
      trialBalance: (json['trial_balance'] as List? ?? []).map((e) => LedgerRow.fromJson(e as Map<String, dynamic>)).toList(),
      totalAssets: parseMoney(balanceSheet['total_assets']),
      totalLiabilities: parseMoney(balanceSheet['total_liabilities']),
      totalEquity: parseMoney(balanceSheet['total_equity']),
      totalRevenue: parseMoney(pnl['total_revenue']),
      totalExpense: parseMoney(pnl['total_expense']),
      netIncome: parseMoney(pnl['net_income']),
      operatingInflow: parseMoney(cashFlow['operating_inflow']),
      operatingOutflow: parseMoney(cashFlow['operating_outflow']),
      netCashFlow: parseMoney(cashFlow['net_cash_flow']),
      cashInHand: parseMoney(cashFlow['cash_in_hand']),
      bankBalance: parseMoney(cashFlow['bank_balance']),
    );
  }
}
