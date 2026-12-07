import '../core/paginated.dart';
import 'provider.dart';

class ProviderCommission {
  final int id;
  final int providerId;
  final ServiceProvider? provider;
  final int? bookingId;
  final String commissionType;
  final double commissionAmount;
  final double adjustmentAmount;
  final double payableAmount;
  final String approvalStatus;
  final String paymentStatus;
  final String? createdAt;

  ProviderCommission({
    required this.id,
    required this.providerId,
    this.provider,
    this.bookingId,
    required this.commissionType,
    required this.commissionAmount,
    required this.adjustmentAmount,
    required this.payableAmount,
    required this.approvalStatus,
    required this.paymentStatus,
    this.createdAt,
  });

  factory ProviderCommission.fromJson(Map<String, dynamic> json) => ProviderCommission(
        id: json['id'] as int,
        providerId: json['provider_id'] as int,
        provider: json['provider'] is Map
            ? ServiceProvider.fromJson(json['provider'] as Map<String, dynamic>)
            : null,
        bookingId: json['booking_id'] as int?,
        commissionType: json['commission_type']?.toString() ?? '',
        commissionAmount: parseMoney(json['commission_amount']),
        adjustmentAmount: parseMoney(json['adjustment_amount']),
        payableAmount: parseMoney(json['payable_amount']),
        approvalStatus: json['approval_status']?.toString() ?? '',
        paymentStatus: json['payment_status']?.toString() ?? '',
        createdAt: json['created_at'] as String?,
      );

  static const types = ['fixed_per_visit', 'percentage', 'fixed_monthly', 'service_wise'];
  static const approvalStatuses = ['pending', 'approved', 'rejected'];
  static const paymentStatuses = ['unpaid', 'paid'];
}
