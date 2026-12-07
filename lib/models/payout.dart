import '../core/paginated.dart';
import 'provider.dart';

class ProviderPayout {
  final int id;
  final String payoutReference;
  final int providerId;
  final ServiceProvider? provider;
  final String payoutPeriod;
  final double totalAmount;
  final String paymentMethod;
  final String? transactionReference;
  final String payoutStatus;
  final String? paidAt;
  final String? createdAt;

  ProviderPayout({
    required this.id,
    required this.payoutReference,
    required this.providerId,
    this.provider,
    required this.payoutPeriod,
    required this.totalAmount,
    required this.paymentMethod,
    this.transactionReference,
    required this.payoutStatus,
    this.paidAt,
    this.createdAt,
  });

  factory ProviderPayout.fromJson(Map<String, dynamic> json) => ProviderPayout(
        id: json['id'] as int,
        payoutReference: json['payout_reference']?.toString() ?? '',
        providerId: json['provider_id'] as int,
        provider: json['provider'] is Map
            ? ServiceProvider.fromJson(json['provider'] as Map<String, dynamic>)
            : null,
        payoutPeriod: json['payout_period']?.toString() ?? '',
        totalAmount: parseMoney(json['total_amount']),
        paymentMethod: json['payment_method']?.toString() ?? '',
        transactionReference: json['transaction_reference'] as String?,
        payoutStatus: json['payout_status']?.toString() ?? '',
        paidAt: json['paid_at'] as String?,
        createdAt: json['created_at'] as String?,
      );

  static const statuses = ['pending', 'approved', 'paid', 'rejected'];
}
