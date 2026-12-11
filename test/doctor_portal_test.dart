import 'package:flutter_test/flutter_test.dart';
import 'package:swasti_app/features/doctor/rx_catalog.dart';
import 'package:swasti_app/models/doctor_portal.dart';
import 'package:swasti_app/models/user.dart';

void main() {
  test('User parses is_doctor flag with safe default', () {
    final doc = User.fromJson({
      'id': 1,
      'name': 'Dr. Rahim',
      'email': 'rahim@example.com',
      'roles': ['service_provider'],
      'is_admin_staff': false,
      'is_provider': true,
      'is_doctor': true,
      'two_factor_enabled': false,
    });
    expect(doc.isDoctor, isTrue);

    final nurse = User.fromJson({
      'id': 2,
      'name': 'Nurse Karima',
      'email': 'karima@example.com',
      'roles': ['service_provider'],
      'is_admin_staff': false,
      'is_provider': true,
      'two_factor_enabled': false,
    });
    expect(nurse.isDoctor, isFalse);
  });

  test('PrescriptionPadData round-trips to/from web-compatible JSON', () {
    final med = createMedicineFromCatalog(findCatalogById('napa-500')!);
    final pad = PrescriptionPadData(
      complaints: const [ComplaintItem(id: 'c1', name: 'Fever', duration: '3', unit: 'days', note: 'Evening rise')],
      histories: const [HistoryItem(id: 'h1', category: 'Drug', name: 'NSAID Allergy')],
      exam: const GeneralExamState(systolic: '120', diastolic: '80', pulse: '76', pulseRhythm: 'Regular', temperature: '101', observations: ['Anaemia: Absent']),
      diagnoses: const [DiagnosisItem(id: 'd1', name: 'Dengue Fever', query: true)],
      investigations: const [InvestigationItem(id: 'i1', name: 'CBC', instruction: 'Urgent')],
      medicines: [med],
      advices: const [AdviceItem(id: 'a1', text: 'সময়মত ঔষধ সেবন করুন')],
      followUp: const FollowUpState(date: '2026-12-18', relativeValue: '7', relativeUnit: 'দিন', notes: ['৭ দিন পর আবার আসবেন।']),
    );

    final restored = PrescriptionPadData.fromJson(pad.toJson());
    expect(restored.complaints.single.name, 'Fever');
    expect(restored.histories.single.category, 'Drug');
    expect(restored.exam.systolic, '120');
    expect(restored.diagnoses.single.query, isTrue);
    expect(restored.investigations.single.instruction, 'Urgent');
    expect(restored.medicines.single.brand, 'Napa 500 mg');
    expect(restored.advices.single.text, 'সময়মত ঔষধ সেবন করুন');
    expect(restored.followUp.date, '2026-12-18');
  });

  test('Bangla <-> English dosage conversion and formatting match web rules', () {
    final napa = createMedicineFromCatalog(findCatalogById('napa-500')!);
    final bnDisplay = formatMedicineDisplay(napa);
    expect(bnDisplay.title, 'Tab. Napa 500 mg');
    expect(bnDisplay.dosage, '১ + ১ + ১ টি');
    expect(bnDisplay.duration, '৫ দিন');
    expect(bnDisplay.instructions, 'খাওয়ার পরে');

    final enNapa = convertMedicineLanguage(napa, toBangla: false);
    final enDisplay = formatMedicineDisplay(enNapa);
    expect(enDisplay.dosage, '1 + 1 + 1 tab');
    expect(enDisplay.duration, '5 days');
    expect(enDisplay.instructions, 'After meal');
  });

  test('Clinical serializers produce expected text output', () {
    expect(
      serializeComplaints(const [ComplaintItem(id: '1', name: 'Fever', duration: '3', unit: 'days', note: 'High')]),
      'Fever (for 3 days) — High',
    );
    expect(
      serializeDiagnoses(const [DiagnosisItem(id: '1', name: 'Dengue', query: true)]),
      '? Dengue',
    );
    final examRes = serializeExaminations(const GeneralExamState(
      systolic: '130',
      diastolic: '85',
      pulse: '80',
      pulseRhythm: 'Regular',
      temperature: '98.6',
      weight: '70',
      observations: ['Anaemia: Absent'],
    ));
    expect(examRes.vitals['bp'], '130/85');
    expect(examRes.vitals['pulse'], '80 (Regular)');
    expect(examRes.examinations, contains('Anaemia: Absent'));
  });
}
