import '../core/paginated.dart';

class ServiceProvider {
  final int id;
  final String providerCode;
  final String name;
  final String type;
  final String phone;
  final String email;
  final String? qualification;
  final String? registrationNumber;
  final String verificationStatus;
  final String? serviceArea;
  final String availabilityStatus;
  final String paymentModel;
  final double commissionRate;
  final bool isActive;
  final int? totalJobs;
  final int? completedJobs;
  final String? createdAt;
  final String? updatedAt;

  ServiceProvider({
    required this.id,
    required this.providerCode,
    required this.name,
    required this.type,
    required this.phone,
    required this.email,
    this.qualification,
    this.registrationNumber,
    required this.verificationStatus,
    this.serviceArea,
    required this.availabilityStatus,
    required this.paymentModel,
    required this.commissionRate,
    required this.isActive,
    this.totalJobs,
    this.completedJobs,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceProvider.fromJson(Map<String, dynamic> json) => ServiceProvider(
        id: json['id'] as int,
        providerCode: json['provider_code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        qualification: json['qualification'] as String?,
        registrationNumber: json['registration_number'] as String?,
        verificationStatus: json['verification_status']?.toString() ?? 'pending',
        serviceArea: json['service_area'] as String?,
        availabilityStatus: json['availability_status']?.toString() ?? 'inactive',
        paymentModel: json['payment_model']?.toString() ?? '',
        commissionRate: parseMoney(json['commission_rate']),
        isActive: json['is_active'] as bool? ?? true,
        totalJobs: parseIntOrNull(json['total_jobs']),
        completedJobs: parseIntOrNull(json['completed_jobs']),
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const types = ['doctor', 'nurse', 'collector', 'radiology_technician', 'radiologist'];
  static const availabilityStatuses = ['available', 'active', 'busy', 'on_leave', 'inactive', 'suspended'];
  static const verificationStatuses = ['pending', 'verified', 'rejected'];
  static const paymentModels = ['fixed_per_visit', 'percentage', 'fixed_monthly', 'service_wise'];
}
