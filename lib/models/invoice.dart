import '../core/paginated.dart';
import 'patient.dart';
import 'payment.dart';

class Invoice {
  final int id;
  final String invoiceNumber;
  final int? bookingId;
  final int patientId;
  final Patient? patient;
  final double subtotal;
  final double discount;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;
  final String status;
  final String issueDate;
  final List<Payment> payments;
  final String? createdAt;
  final String? updatedAt;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    this.bookingId,
    required this.patientId,
    this.patient,
    required this.subtotal,
    required this.discount,
    required this.taxAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueAmount,
    required this.status,
    required this.issueDate,
    this.payments = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
        id: json['id'] as int,
        invoiceNumber: json['invoice_number']?.toString() ?? '',
        bookingId: json['booking_id'] as int?,
        patientId: json['patient_id'] as int,
        patient: json['patient'] is Map ? Patient.fromJson(json['patient'] as Map<String, dynamic>) : null,
        subtotal: parseMoney(json['subtotal']),
        discount: parseMoney(json['discount']),
        taxAmount: parseMoney(json['tax_amount']),
        totalAmount: parseMoney(json['total_amount']),
        paidAmount: parseMoney(json['paid_amount']),
        dueAmount: parseMoney(json['due_amount']),
        status: json['status']?.toString() ?? '',
        issueDate: json['issue_date']?.toString() ?? '',
        payments: (json['payments'] as List? ?? []).map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList(),
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const statuses = ['unpaid', 'partially_paid', 'paid', 'cancelled'];
}
