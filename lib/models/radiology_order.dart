class RadiologyOrder {
  final int id;
  final int bookingId;
  final int patientId;
  final int? technicianId;
  final int? reportingProfessionalId;
  final int? radiologyEquipmentId;
  final String serviceType;
  final String? preparationInstructions;
  final String? appointmentDatetime;
  final String stage;
  final String? reportFile;
  final String? reportVerificationStatus;
  final int? reportReviewerId;
  final String? reportVerifiedAt;
  final String? reportDeliveredAt;
  final String? performedAt;
  final String? createdAt;
  final String? updatedAt;

  RadiologyOrder({
    required this.id,
    required this.bookingId,
    required this.patientId,
    this.technicianId,
    this.reportingProfessionalId,
    this.radiologyEquipmentId,
    required this.serviceType,
    this.preparationInstructions,
    this.appointmentDatetime,
    required this.stage,
    this.reportFile,
    this.reportVerificationStatus,
    this.reportReviewerId,
    this.reportVerifiedAt,
    this.reportDeliveredAt,
    this.performedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory RadiologyOrder.fromJson(Map<String, dynamic> json) => RadiologyOrder(
        id: json['id'] as int,
        bookingId: json['booking_id'] as int,
        patientId: json['patient_id'] as int,
        technicianId: json['technician_id'] as int?,
        reportingProfessionalId: json['reporting_professional_id'] as int?,
        radiologyEquipmentId: json['radiology_equipment_id'] as int?,
        serviceType: json['service_type']?.toString() ?? '',
        preparationInstructions: json['preparation_instructions'] as String?,
        appointmentDatetime: json['appointment_datetime'] as String?,
        stage: json['stage']?.toString() ?? '',
        reportFile: json['report_file'] as String?,
        reportVerificationStatus: json['report_verification_status'] as String?,
        reportReviewerId: json['report_reviewer_id'] as int?,
        reportVerifiedAt: json['report_verified_at'] as String?,
        reportDeliveredAt: json['report_delivered_at'] as String?,
        performedAt: json['performed_at'] as String?,
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const serviceTypes = ['xray', 'usg', 'ecg', 'other'];
  static const stages = [
    'new', 'confirmed', 'technician_assigned', 'scheduled', 'on_the_way', 'service_started',
    'completed', 'report_pending', 'report_ready', 'delivered',
  ];
}
