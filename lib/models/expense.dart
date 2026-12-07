import '../core/paginated.dart';

class Expense {
  final int id;
  final String expenseNumber;
  final int expenseCategoryId;
  final String? category;
  final String expenseDate;
  final double amount;
  final String paymentMethod;
  final String? vendor;
  final String? description;
  final String approvalStatus;
  final String? approvedBy;
  final String? createdAt;

  Expense({
    required this.id,
    required this.expenseNumber,
    required this.expenseCategoryId,
    this.category,
    required this.expenseDate,
    required this.amount,
    required this.paymentMethod,
    this.vendor,
    this.description,
    required this.approvalStatus,
    this.approvedBy,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as int,
        expenseNumber: json['expense_number']?.toString() ?? '',
        expenseCategoryId: json['expense_category_id'] as int,
        category: json['category'] as String?,
        expenseDate: json['expense_date']?.toString() ?? '',
        amount: parseMoney(json['amount']),
        paymentMethod: json['payment_method']?.toString() ?? '',
        vendor: json['vendor'] as String?,
        description: json['description'] as String?,
        approvalStatus: json['approval_status']?.toString() ?? '',
        approvedBy: json['approved_by'] as String?,
        createdAt: json['created_at'] as String?,
      );

  static const paymentMethods = ['cash', 'bank_transfer', 'bkash', 'nagad', 'card'];
  static const approvalStatuses = ['pending', 'approved', 'rejected'];
}
