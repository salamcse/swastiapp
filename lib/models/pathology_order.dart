class PathologyOrder {
  final int id;
  final int bookingId;
  final int patientId;
  final int? collectorId;
  final int? labPartnerId;
  final String? testName;
  final String stage;
  final String? sampleId;
  final String? sampleType;
  final String? sampleCondition;
  final String? handoverAcknowledgement;
  final String? rejectionReason;
  final String? reportFile;
  final String? reportVerificationStatus;
  final int? reportReviewerId;
  final String? reportVerifiedAt;
  final String? reportDeliveredAt;
  final String? collectedAt;
  final String? createdAt;
  final String? updatedAt;

  PathologyOrder({
    required this.id,
    required this.bookingId,
    required this.patientId,
    this.collectorId,
    this.labPartnerId,
    this.testName,
    required this.stage,
    this.sampleId,
    this.sampleType,
    this.sampleCondition,
    this.handoverAcknowledgement,
    this.rejectionReason,
    this.reportFile,
    this.reportVerificationStatus,
    this.reportReviewerId,
    this.reportVerifiedAt,
    this.reportDeliveredAt,
    this.collectedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory PathologyOrder.fromJson(Map<String, dynamic> json) => PathologyOrder(
        id: json['id'] as int,
        bookingId: json['booking_id'] as int,
        patientId: json['patient_id'] as int,
        collectorId: json['collector_id'] as int?,
        labPartnerId: json['lab_partner_id'] as int?,
        testName: json['test_name'] as String?,
        stage: json['stage']?.toString() ?? '',
        sampleId: json['sample_id'] as String?,
        sampleType: json['sample_type'] as String?,
        sampleCondition: json['sample_condition'] as String?,
        handoverAcknowledgement: json['handover_acknowledgement'] as String?,
        rejectionReason: json['rejection_reason'] as String?,
        reportFile: json['report_file'] as String?,
        reportVerificationStatus: json['report_verification_status'] as String?,
        reportReviewerId: json['report_reviewer_id'] as int?,
        reportVerifiedAt: json['report_verified_at'] as String?,
        reportDeliveredAt: json['report_delivered_at'] as String?,
        collectedAt: json['collected_at'] as String?,
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const stages = [
    'booking_confirmed', 'collector_assigned', 'collector_accepted', 'on_the_way', 'arrived',
    'sample_collected', 'sample_id_generated', 'lab_handover', 'lab_received', 'processing',
    'report_ready', 'report_verified', 'report_delivered', 'completed',
  ];
}
