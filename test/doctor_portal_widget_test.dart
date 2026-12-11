import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swasti_app/core/api_client.dart';
import 'package:swasti_app/core/token_storage.dart';
import 'package:swasti_app/features/doctor/doctor_portal_repository.dart';
import 'package:swasti_app/features/doctor/screens/doctor_portal_screen.dart';
import 'package:swasti_app/models/doctor_portal.dart';

class _FakeDoctorPortalRepository extends DoctorPortalRepository {
  _FakeDoctorPortalRepository() : super(ApiClient(TokenStorage()));

  final List<Map<String, dynamic>> createdPayloads = [];
  final List<int> smsSentIds = [];

  final DoctorProfile _doctor = const DoctorProfile(
    id: 10,
    name: 'Dr. Farhana Yasmin',
    designation: 'Senior Consultant',
    qualifications: 'MBBS, FCPS (Medicine)',
    bmdcNumber: 'A-55123',
    specialtyName: 'Medicine',
    currentHospital: 'Swasti Medical Center',
    availableDays: ['Sat', 'Sun', 'Mon'],
  );

  final DoctorPatient _patient = const DoctorPatient(
    id: 101,
    patientCode: 'PAT-000101',
    name: 'Karim Uddin',
    phone: '01712345678',
    gender: 'male',
    dateOfBirth: '1990-05-10',
    medicalAlerts: 'Penicillin Allergy',
  );

  final List<DoctorPrescription> _prescriptions = [];

  @override
  Future<DoctorPortalData> fetchPortal() async {
    return DoctorPortalData(
      doctor: _doctor,
      patients: [_patient],
      prescriptions: List.of(_prescriptions),
      appointments: [
        DoctorAppointment(
          id: 501,
          bookingCode: 'SW-2026-0501',
          patientId: _patient.id,
          name: _patient.name,
          phone: _patient.phone,
          type: 'consultation',
          serviceType: 'consultation',
          status: 'confirmed',
          preferredDate: '2026-12-15',
          preferredTime: '10:30 AM',
          notes: 'High fever',
          patient: _patient,
        ),
      ],
      templates: const [],
      site: const {
        'site_name': 'Swasti Health',
        'address': 'Dhanmondi, Dhaka',
        'phone': '09612-000000',
      },
    );
  }

  @override
  Future<({DoctorPrescription prescription, String message})> createPrescription(Map<String, dynamic> payload) async {
    createdPayloads.add(payload);
    final rx = DoctorPrescription(
      id: 900 + _prescriptions.length,
      prescriptionCode: 'RX-20261211-000${_prescriptions.length + 1}',
      doctorId: _doctor.id,
      patientId: _patient.id,
      bookingId: payload['booking_id'] as int?,
      chiefComplaints: payload['chief_complaints'] as String?,
      diagnosis: payload['diagnosis'] as String?,
      medicines: (payload['medicines'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(SavedMedicineRow.fromJson)
          .toList(),
      advice: payload['advice'] as String?,
      status: (payload['status'] as String?) ?? 'final',
      createdAt: '2026-12-11T12:00:00Z',
      patient: _patient,
      doctor: _doctor,
    );
    _prescriptions.insert(0, rx);
    return (prescription: rx, message: 'Prescription ${rx.prescriptionCode} saved & submitted.');
  }

  @override
  Future<PrescriptionPrintData> fetchPrescriptionForPrint(int id) async {
    final rx = _prescriptions.firstWhere((p) => p.id == id);
    return PrescriptionPrintData(
      prescription: rx,
      site: const {'site_name': 'Swasti Health', 'address': 'Dhanmondi, Dhaka'},
    );
  }

  @override
  Future<String> sendPrescriptionSms(int id) async {
    smsSentIds.add(id);
    return 'Prescription SMS queued & logged for 01712345678.';
  }
}

void main() {
  testWidgets('Doctor Portal end-to-end flow: booked patient -> Rx pad -> template -> save -> history -> print',
      (WidgetTester tester) async {
    final fakeRepo = _FakeDoctorPortalRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          doctorPortalRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const MaterialApp(
          home: DoctorPortalScreen(isRootHome: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Booked Patients view loads with doctor profile and booked patient
    expect(find.text('Dr. Farhana Yasmin'), findsOneWidget);
    expect(find.text('Karim Uddin'), findsOneWidget);
    expect(find.text('SW-2026-0501'), findsOneWidget);

    // 2. Tap Write Rx on booked patient -> opens Digital Rx Pad pre-filled with alert
    await tester.tap(find.text('Write Rx'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Medical Alert: Penicillin Allergy'), findsOneWidget);
    expect(find.textContaining('High fever'), findsOneWidget);

    // 3. Apply a built-in template from Templates sheet
    await tester.tap(find.text('Templates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viral Fever / URI (বাংলা + EN)'));
    await tester.pumpAndSettle();

    // Scroll down to Rx section and verify medicines from template appear on the pad
    final padScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Rx,'), 250, scrollable: padScrollable);
    await tester.pumpAndSettle();
    expect(find.textContaining('Napa 500 mg', findRichText: true), findsOneWidget);

    // 4. Open Medicine Rx picker, toggle EN, verify conversion, close sheet
    await tester.tap(find.text('Rx,'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Verify EN dosage rendered on the pad after toggle
    expect(find.textContaining('1 + 1 + 1 tab'), findsOneWidget);

    // Wait for template toast to dismiss so bottom action bar is unobstructed
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 5. Tap Save -> creates finalized prescription via repository
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(fakeRepo.createdPayloads, hasLength(1));
    expect(fakeRepo.createdPayloads.single['status'], 'final');
    expect(fakeRepo.createdPayloads.single['booking_id'], 501);
    expect((fakeRepo.createdPayloads.single['medicines'] as List).isNotEmpty, isTrue);

    // 6. Switch to History tab, verify saved prescription, send SMS, and open Print view
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('RX-20261211-0001'), findsOneWidget);

    await tester.tap(find.text('SMS'));
    await tester.pumpAndSettle();
    expect(fakeRepo.smsSentIds, [900]);

    await tester.tap(find.text('Print'));
    await tester.pumpAndSettle();

    // 7. Printable Prescription view displays letterhead, patient strip, medicines & advice
    expect(find.text('Rx RX-20261211-0001'), findsOneWidget);
    expect(find.textContaining('BMDC Reg. No: A-55123'), findsOneWidget);
    final printScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Copy Rx Text'), 250, scrollable: printScrollable);
    expect(find.text('Copy Rx Text'), findsOneWidget);
  });
}
