class Consultation {
  final int id;
  final int bookingId;
  final int patientId;
  final int? doctorId;
  final String? scheduledAt;
  final String? startedAt;
  final String? completedAt;
  final String? videoSessionReference;
  final String status;
  final String? clinicalNotes;
  final String? assessment;
  final String? advice;
  final String? prescriptionFile;
  final String? followUpDate;
  final String? createdAt;
  final String? updatedAt;

  Consultation({
    required this.id,
    required this.bookingId,
    required this.patientId,
    this.doctorId,
    this.scheduledAt,
    this.startedAt,
    this.completedAt,
    this.videoSessionReference,
    required this.status,
    this.clinicalNotes,
    this.assessment,
    this.advice,
    this.prescriptionFile,
    this.followUpDate,
    this.createdAt,
    this.updatedAt,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) => Consultation(
        id: json['id'] as int,
        bookingId: json['booking_id'] as int,
        patientId: json['patient_id'] as int,
        doctorId: json['doctor_id'] as int?,
        scheduledAt: json['scheduled_at'] as String?,
        startedAt: json['started_at'] as String?,
        completedAt: json['completed_at'] as String?,
        videoSessionReference: json['video_session_reference'] as String?,
        status: json['status']?.toString() ?? '',
        clinicalNotes: json['clinical_notes'] as String?,
        assessment: json['assessment'] as String?,
        advice: json['advice'] as String?,
        prescriptionFile: json['prescription_file'] as String?,
        followUpDate: json['follow_up_date'] as String?,
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const statuses = [
    'new', 'confirmed', 'doctor_assigned', 'scheduled', 'consultation_started', 'completed', 'cancelled',
    'rescheduled', 'no_show', 'refunded',
  ];
}
