import '../core/app_config.dart';
import 'doctor_portal.dart' show DoctorKycDocuments;

/// Nurse profile mirrors the `Provider` (type=nurse) record returned by
/// NursePortalController — nurses have no separate model of their own.
class NurseProfile {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? photo;
  final String? qualification;
  final String? registrationNumber;
  final int? experienceYears;
  final List<String> nursingSpecialties;
  final List<String> availableDays;
  final String? serviceArea;
  final String? currentHospital;
  final String? bio;
  final String? emergencyContact;
  final String? providerCode;
  final String? referralCode;
  final String? availabilityStatus;
  final String? verificationStatus;
  final String? nidNumber;
  final String? payoutMethod;
  final String? bkashNumber;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNumber;
  final String? bankBranch;
  final DoctorKycDocuments? kycDocuments;

  const NurseProfile({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.photo,
    this.qualification,
    this.registrationNumber,
    this.experienceYears,
    this.nursingSpecialties = const [],
    this.availableDays = const [],
    this.serviceArea,
    this.currentHospital,
    this.bio,
    this.emergencyContact,
    this.providerCode,
    this.referralCode,
    this.availabilityStatus,
    this.verificationStatus,
    this.nidNumber,
    this.payoutMethod,
    this.bkashNumber,
    this.bankName,
    this.bankAccountName,
    this.bankAccountNumber,
    this.bankBranch,
    this.kycDocuments,
  });

  factory NurseProfile.fromJson(Map<String, dynamic> json) {
    final rawKyc = json['kyc_documents'];
    return NurseProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      photo: json['photo'] as String?,
      qualification: json['qualification'] as String?,
      registrationNumber: json['registration_number'] as String?,
      experienceYears: (json['experience_years'] as num?)?.toInt(),
      nursingSpecialties: (json['nursing_specialties'] as List? ?? []).map((e) => e.toString()).toList(),
      availableDays: (json['available_days'] as List? ?? []).map((e) => e.toString()).toList(),
      serviceArea: json['service_area'] as String?,
      currentHospital: json['current_hospital'] as String?,
      bio: json['bio'] as String?,
      emergencyContact: json['emergency_contact'] as String?,
      providerCode: json['provider_code'] as String?,
      referralCode: json['referral_code'] as String?,
      availabilityStatus: json['availability_status'] as String?,
      verificationStatus: json['verification_status'] as String?,
      nidNumber: json['nid_number'] as String?,
      payoutMethod: json['payout_method'] as String?,
      bkashNumber: json['bkash_number'] as String?,
      bankName: json['bank_name'] as String?,
      bankAccountName: json['bank_account_name'] as String?,
      bankAccountNumber: json['bank_account_number'] as String?,
      bankBranch: json['bank_branch'] as String?,
      kycDocuments: rawKyc is Map<String, dynamic> ? DoctorKycDocuments.fromJson(rawKyc) : null,
    );
  }

  String? get photoUrl {
    final p = photo?.trim();
    if (p == null || p.isEmpty) return null;
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    final uri = Uri.parse(AppConfig.apiBaseUrl);
    final origin = '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
    return p.startsWith('/') ? '$origin$p' : '$origin/$p';
  }
}

String nurseInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).toList();
  if (parts.isEmpty) return 'N';
  return parts.map((w) => w[0].toUpperCase()).join();
}

/// A patient embedded in a booking, as returned by BookingResource.patient.
class AssignmentPatient {
  final int id;
  final String name;
  final String? phone;
  final String? gender;
  final String? dateOfBirth;
  final String? address;
  final String? medicalAlerts;

  const AssignmentPatient({
    required this.id,
    required this.name,
    this.phone,
    this.gender,
    this.dateOfBirth,
    this.address,
    this.medicalAlerts,
  });

  factory AssignmentPatient.fromJson(Map<String, dynamic> json) => AssignmentPatient(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone'] as String?,
        gender: json['gender'] as String?,
        dateOfBirth: json['date_of_birth'] as String?,
        address: json['address'] as String?,
        medicalAlerts: json['medical_alerts'] as String?,
      );
}

/// A booking embedded in an assignment, as returned by BookingResource.
class AssignmentBooking {
  final int id;
  final String bookingCode;
  final String type;
  final String serviceType;
  final String? serviceArea;
  final String? patientAddress;
  final String name;
  final String? phone;
  final String? preferredDate;
  final String? preferredTime;
  final String? notes;
  final num totalAmount;
  final String status;
  final AssignmentPatient? patient;

  const AssignmentBooking({
    required this.id,
    required this.bookingCode,
    required this.type,
    required this.serviceType,
    this.serviceArea,
    this.patientAddress,
    required this.name,
    this.phone,
    this.preferredDate,
    this.preferredTime,
    this.notes,
    this.totalAmount = 0,
    required this.status,
    this.patient,
  });

  factory AssignmentBooking.fromJson(Map<String, dynamic> json) => AssignmentBooking(
        id: (json['id'] as num?)?.toInt() ?? 0,
        bookingCode: json['booking_code']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        serviceType: json['service_type']?.toString() ?? '',
        serviceArea: json['service_area'] as String?,
        patientAddress: json['patient_address'] as String?,
        name: json['name']?.toString() ?? '',
        phone: json['phone'] as String?,
        preferredDate: json['preferred_date'] as String?,
        preferredTime: json['preferred_time'] as String?,
        notes: json['notes'] as String?,
        totalAmount: json['total_amount'] is num
            ? json['total_amount'] as num
            : num.tryParse(json['total_amount']?.toString() ?? '') ?? 0,
        status: json['status']?.toString() ?? '',
        patient: json['patient'] is Map<String, dynamic> ? AssignmentPatient.fromJson(json['patient']) : null,
      );
}

class NurseAssignment {
  final int id;
  final int bookingId;
  final AssignmentBooking? booking;
  final String assignmentStatus;
  final String? assignedAt;
  final String? acceptedAt;
  final String? rejectedAt;
  final String? rejectionReason;

  const NurseAssignment({
    required this.id,
    required this.bookingId,
    this.booking,
    required this.assignmentStatus,
    this.assignedAt,
    this.acceptedAt,
    this.rejectedAt,
    this.rejectionReason,
  });

  static const statuses = ['pending', 'accepted', 'rejected', 'in_progress', 'completed', 'cancelled'];

  factory NurseAssignment.fromJson(Map<String, dynamic> json) => NurseAssignment(
        id: (json['id'] as num?)?.toInt() ?? 0,
        bookingId: (json['booking_id'] as num?)?.toInt() ?? 0,
        booking: json['booking'] is Map<String, dynamic> ? AssignmentBooking.fromJson(json['booking']) : null,
        assignmentStatus: json['assignment_status']?.toString() ?? '',
        assignedAt: json['assigned_at'] as String?,
        acceptedAt: json['accepted_at'] as String?,
        rejectedAt: json['rejected_at'] as String?,
        rejectionReason: json['rejection_reason'] as String?,
      );
}
