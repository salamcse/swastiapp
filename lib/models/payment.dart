import '../core/paginated.dart';

class Payment {
  final int id;
  final String paymentReference;
  final int invoiceId;
  final int patientId;
  final String paymentMethod;
  final String? transactionReference;
  final double amount;
  final String status;
  final String? receivedAt;
  final String? receivedBy;
  final int? reversalOfId;
  final String? createdAt;

  Payment({
    required this.id,
    required this.paymentReference,
    required this.invoiceId,
    required this.patientId,
    required this.paymentMethod,
    this.transactionReference,
    required this.amount,
    required this.status,
    this.receivedAt,
    this.receivedBy,
    this.reversalOfId,
    this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'] as int,
        paymentReference: json['payment_reference']?.toString() ?? '',
        invoiceId: json['invoice_id'] as int,
        patientId: json['patient_id'] as int,
        paymentMethod: json['payment_method']?.toString() ?? '',
        transactionReference: json['transaction_reference'] as String?,
        amount: parseMoney(json['amount']),
        status: json['status']?.toString() ?? '',
        receivedAt: json['received_at'] as String?,
        receivedBy: json['received_by'] as String?,
        reversalOfId: json['reversal_of_id'] as int?,
        createdAt: json['created_at'] as String?,
      );

  static const methods = ['cash', 'bank_transfer', 'bkash', 'nagad', 'card'];
  static const statuses = ['completed', 'pending', 'reversed'];
}
