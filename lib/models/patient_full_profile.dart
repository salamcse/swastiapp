import 'booking.dart';
import 'invoice.dart';
import 'patient.dart';
import 'patient_detail.dart';
import 'pathology_order.dart';
import 'radiology_order.dart';

/// The rich patient profile returned by GET /patients/{id} — mirrors the
/// web admin panel's patient show page (bookings, invoices, reports,
/// complaints, feedback, consents, medical records, prescriptions, addresses)
/// in one response instead of many separate round trips.
class PatientFullProfile {
  final Patient patient;
  final List<Booking> bookings;
  final List<Invoice> invoices;
  final List<PathologyOrder> pathologyOrders;
  final List<RadiologyOrder> radiologyOrders;
  final List<PatientComplaint> complaints;
  final List<PatientFeedback> feedbacks;
  final List<PatientConsent> consents;
  final List<PatientMedicalRecord> medicalRecords;
  final List<PatientPrescriptionSummary> prescriptions;
  final List<PatientAddressEntry> addresses;

  PatientFullProfile({
    required this.patient,
    required this.bookings,
    required this.invoices,
    required this.pathologyOrders,
    required this.radiologyOrders,
    required this.complaints,
    required this.feedbacks,
    required this.consents,
    required this.medicalRecords,
    required this.prescriptions,
    required this.addresses,
  });

  factory PatientFullProfile.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(String key, T Function(Map<String, dynamic>) fromJson) =>
        (json[key] as List? ?? []).map((e) => fromJson(e as Map<String, dynamic>)).toList();

    return PatientFullProfile(
      patient: Patient.fromJson(json),
      bookings: parseList('bookings', Booking.fromJson),
      invoices: parseList('invoices', Invoice.fromJson),
      pathologyOrders: parseList('pathology_orders', PathologyOrder.fromJson),
      radiologyOrders: parseList('radiology_orders', RadiologyOrder.fromJson),
      complaints: parseList('complaints', PatientComplaint.fromJson),
      feedbacks: parseList('feedbacks', PatientFeedback.fromJson),
      consents: parseList('consents', PatientConsent.fromJson),
      medicalRecords: parseList('medical_records', PatientMedicalRecord.fromJson),
      prescriptions: parseList('prescriptions', PatientPrescriptionSummary.fromJson),
      addresses: parseList('addresses', PatientAddressEntry.fromJson),
    );
  }
}
