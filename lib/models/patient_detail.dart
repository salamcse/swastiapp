class PatientComplaint {
  final int id;
  final String complaintNumber;
  final String? category;
  final String? description;
  final String priority;
  final String status;
  final String? resolutionNotes;
  final String? createdAt;

  PatientComplaint({
    required this.id,
    required this.complaintNumber,
    this.category,
    this.description,
    required this.priority,
    required this.status,
    this.resolutionNotes,
    this.createdAt,
  });

  factory PatientComplaint.fromJson(Map<String, dynamic> json) => PatientComplaint(
        id: json['id'] as int,
        complaintNumber: json['complaint_number']?.toString() ?? '',
        category: json['category'] as String?,
        description: json['description'] as String?,
        priority: json['priority']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        resolutionNotes: json['resolution_notes'] as String?,
        createdAt: json['created_at'] as String?,
      );
}

class PatientFeedback {
  final int id;
  final int? bookingId;
  final int? providerId;
  final int? rating;
  final String? comments;
  final String? createdAt;

  PatientFeedback({required this.id, this.bookingId, this.providerId, this.rating, this.comments, this.createdAt});

  factory PatientFeedback.fromJson(Map<String, dynamic> json) => PatientFeedback(
        id: json['id'] as int,
        bookingId: json['booking_id'] as int?,
        providerId: json['provider_id'] as int?,
        rating: json['rating'] as int?,
        comments: json['comments'] as String?,
        createdAt: json['created_at'] as String?,
      );
}

class PatientConsent {
  final int id;
  final String consentType;
  final String? consentTextVersion;
  final String consentStatus;
  final String? consentedBy;
  final String? consentDate;
  final String? revokedAt;

  PatientConsent({
    required this.id,
    required this.consentType,
    this.consentTextVersion,
    required this.consentStatus,
    this.consentedBy,
    this.consentDate,
    this.revokedAt,
  });

  factory PatientConsent.fromJson(Map<String, dynamic> json) => PatientConsent(
        id: json['id'] as int,
        consentType: json['consent_type']?.toString() ?? '',
        consentTextVersion: json['consent_text_version'] as String?,
        consentStatus: json['consent_status']?.toString() ?? '',
        consentedBy: json['consented_by'] as String?,
        consentDate: json['consent_date'] as String?,
        revokedAt: json['revoked_at'] as String?,
      );

  static const types = ['general_care', 'diagnostic', 'telemedicine', 'data_sharing'];
}

class PatientMedicalRecord {
  final int id;
  final String recordType;
  final String recordTitle;
  final String? description;
  final String? attachmentName;
  final String? createdByName;
  final String? createdAt;

  PatientMedicalRecord({
    required this.id,
    required this.recordType,
    required this.recordTitle,
    this.description,
    this.attachmentName,
    this.createdByName,
    this.createdAt,
  });

  factory PatientMedicalRecord.fromJson(Map<String, dynamic> json) => PatientMedicalRecord(
        id: json['id'] as int,
        recordType: json['record_type']?.toString() ?? '',
        recordTitle: json['record_title']?.toString() ?? '',
        description: json['description'] as String?,
        attachmentName: json['attachment_name'] as String?,
        createdByName: json['created_by_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  static const types = ['clinical_note', 'allergy', 'diagnosis', 'prescription', 'lab_summary', 'imaging'];
}

class PatientAddressEntry {
  final int id;
  final String addressType;
  final String addressLine;
  final String? areaName;
  final bool isDefault;

  PatientAddressEntry({
    required this.id,
    required this.addressType,
    required this.addressLine,
    this.areaName,
    required this.isDefault,
  });

  factory PatientAddressEntry.fromJson(Map<String, dynamic> json) => PatientAddressEntry(
        id: json['id'] as int,
        addressType: json['address_type']?.toString() ?? '',
        addressLine: json['address_line']?.toString() ?? '',
        areaName: json['area_name'] as String?,
        isDefault: json['is_default'] as bool? ?? false,
      );

  static const types = ['home', 'office', 'relative', 'other'];
}

class PatientPrescriptionSummary {
  final int id;
  final String prescriptionCode;
  final String? doctorName;
  final String? bookingCode;
  final String? diagnosis;
  final String? advice;
  final String? followUpDate;
  final String status;
  final String? createdAt;

  PatientPrescriptionSummary({
    required this.id,
    required this.prescriptionCode,
    this.doctorName,
    this.bookingCode,
    this.diagnosis,
    this.advice,
    this.followUpDate,
    required this.status,
    this.createdAt,
  });

  factory PatientPrescriptionSummary.fromJson(Map<String, dynamic> json) => PatientPrescriptionSummary(
        id: json['id'] as int,
        prescriptionCode: json['prescription_code']?.toString() ?? '',
        doctorName: json['doctor_name'] as String?,
        bookingCode: json['booking_code'] as String?,
        diagnosis: json['diagnosis'] as String?,
        advice: json['advice'] as String?,
        followUpDate: json['follow_up_date'] as String?,
        status: json['status']?.toString() ?? '',
        createdAt: json['created_at'] as String?,
      );
}
