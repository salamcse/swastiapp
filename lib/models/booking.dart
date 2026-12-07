import '../core/paginated.dart';
import 'patient.dart';
import 'provider.dart';

class BookingStatusHistory {
  final int id;
  final String? previousStatus;
  final String newStatus;
  final String? remarks;
  final String? changedBy;
  final String? changedAt;

  BookingStatusHistory({
    required this.id,
    this.previousStatus,
    required this.newStatus,
    this.remarks,
    this.changedBy,
    this.changedAt,
  });

  factory BookingStatusHistory.fromJson(Map<String, dynamic> json) => BookingStatusHistory(
        id: json['id'] as int,
        previousStatus: json['previous_status'] as String?,
        newStatus: json['new_status']?.toString() ?? '',
        remarks: json['remarks'] as String?,
        changedBy: json['changed_by'] as String?,
        changedAt: json['changed_at'] as String?,
      );
}

class Booking {
  final int id;
  final String bookingCode;
  final String type;
  final String bookingSource;
  final String name;
  final String email;
  final String phone;
  final String serviceType;
  final String? serviceArea;
  final String? patientAddress;
  final String? referringDoctor;
  final String preferredDate;
  final String? preferredTime;
  final String? notes;
  final double subtotal;
  final double discount;
  final double visitCharge;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;
  final String paymentStatus;
  final String status;
  final String? cancellationReason;
  final String? assignedAt;
  final String? completedAt;
  final int? patientId;
  final Patient? patient;
  final int? providerId;
  final ServiceProvider? provider;
  final List<BookingStatusHistory> statusHistory;
  final String? createdAt;
  final String? updatedAt;

  Booking({
    required this.id,
    required this.bookingCode,
    required this.type,
    required this.bookingSource,
    required this.name,
    required this.email,
    required this.phone,
    required this.serviceType,
    this.serviceArea,
    this.patientAddress,
    this.referringDoctor,
    required this.preferredDate,
    this.preferredTime,
    this.notes,
    required this.subtotal,
    required this.discount,
    required this.visitCharge,
    required this.taxAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueAmount,
    required this.paymentStatus,
    required this.status,
    this.cancellationReason,
    this.assignedAt,
    this.completedAt,
    this.patientId,
    this.patient,
    this.providerId,
    this.provider,
    this.statusHistory = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as int,
        bookingCode: json['booking_code']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        bookingSource: json['booking_source']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        serviceType: json['service_type']?.toString() ?? '',
        serviceArea: json['service_area'] as String?,
        patientAddress: json['patient_address'] as String?,
        referringDoctor: json['referring_doctor'] as String?,
        preferredDate: json['preferred_date']?.toString() ?? '',
        preferredTime: json['preferred_time'] as String?,
        notes: json['notes'] as String?,
        subtotal: parseMoney(json['subtotal']),
        discount: parseMoney(json['discount']),
        visitCharge: parseMoney(json['visit_charge']),
        taxAmount: parseMoney(json['tax_amount']),
        totalAmount: parseMoney(json['total_amount']),
        paidAmount: parseMoney(json['paid_amount']),
        dueAmount: parseMoney(json['due_amount']),
        paymentStatus: json['payment_status']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        cancellationReason: json['cancellation_reason'] as String?,
        assignedAt: json['assigned_at'] as String?,
        completedAt: json['completed_at'] as String?,
        patientId: json['patient_id'] as int?,
        patient: json['patient'] is Map ? Patient.fromJson(json['patient'] as Map<String, dynamic>) : null,
        providerId: json['provider_id'] as int?,
        provider: json['provider'] is Map
            ? ServiceProvider.fromJson(json['provider'] as Map<String, dynamic>)
            : null,
        statusHistory: (json['status_history'] as List? ?? [])
            .map((e) => BookingStatusHistory.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const statuses = ['pending', 'confirmed', 'assigned', 'in_progress', 'completed', 'cancelled'];
  static const paymentStatuses = ['unpaid', 'partially_paid', 'paid', 'due_approved', 'refunded'];
  static const serviceTypes = ['pathology', 'radiology', 'nursing', 'consultation'];
  static const sources = ['website', 'call_center', 'admin_manual'];
}
