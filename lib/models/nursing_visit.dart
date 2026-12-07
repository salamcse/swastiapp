class NursingVisit {
  final int id;
  final int bookingId;
  final int patientId;
  final int? nurseId;
  final String serviceType;
  final String? scheduledAt;
  final String? actualArrivalAt;
  final String? visitStartAt;
  final String? visitEndAt;
  final String stage;
  final Map<String, dynamic>? vitalSigns;
  final Map<String, dynamic>? checklistResults;
  final String? notes;
  final String? incidentRecord;
  final bool? patientConfirmation;
  final String? createdAt;
  final String? updatedAt;

  NursingVisit({
    required this.id,
    required this.bookingId,
    required this.patientId,
    this.nurseId,
    required this.serviceType,
    this.scheduledAt,
    this.actualArrivalAt,
    this.visitStartAt,
    this.visitEndAt,
    required this.stage,
    this.vitalSigns,
    this.checklistResults,
    this.notes,
    this.incidentRecord,
    this.patientConfirmation,
    this.createdAt,
    this.updatedAt,
  });

  factory NursingVisit.fromJson(Map<String, dynamic> json) => NursingVisit(
        id: json['id'] as int,
        bookingId: json['booking_id'] as int,
        patientId: json['patient_id'] as int,
        nurseId: json['nurse_id'] as int?,
        serviceType: json['service_type']?.toString() ?? '',
        scheduledAt: json['scheduled_at'] as String?,
        actualArrivalAt: json['actual_arrival_at'] as String?,
        visitStartAt: json['visit_start_at'] as String?,
        visitEndAt: json['visit_end_at'] as String?,
        stage: json['stage']?.toString() ?? '',
        vitalSigns: json['vital_signs'] as Map<String, dynamic>?,
        checklistResults: json['checklist_results'] as Map<String, dynamic>?,
        notes: json['notes'] as String?,
        incidentRecord: json['incident_record'] as String?,
        patientConfirmation: json['patient_confirmation'] as bool?,
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const serviceTypes = [
    'general_visit', 'injection', 'dressing', 'catheter_care', 'vitals', 'post_operative', 'elderly_care', 'other',
  ];
  static const stages = [
    'booking_confirmed', 'patient_assessment', 'nurse_assigned', 'nurse_accepted', 'visit_checked_in',
    'service_completed', 'visit_checked_out', 'feedback_received',
  ];
}
