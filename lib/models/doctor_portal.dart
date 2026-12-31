import '../core/app_config.dart';
import 'specialty.dart';

/// Structured clinical pad types and catalogs mirroring
/// `bdhealthplus_new/resources/js/components/doctor/rx-catalog.ts`
/// so prescriptions and templates round-trip seamlessly between web and mobile.

const List<String> kDurationUnits = ['hours', 'days', 'weeks', 'months', 'years', 'long time'];

const List<String> kHistoryCategories = [
  'General',
  'Drug',
  'Investigation',
  'Personal',
  'Family',
  'Others',
];

const List<String> kMedicineForms = [
  'Tablet',
  'Capsule',
  'SC Injection',
  'Syrup',
  'Cream',
  'Inhaler',
  'Drops',
];

const List<String> kPulseRhythms = ['Regular', 'Irregular', 'Drop-Beat'];
const List<String> kInjectionRoutes = ['IM', 'IV', 'SC', 'ID'];
const List<String> kBanglaNums = ['০', '½', '১', '২', '৩', '৪', '৫', '৭', '৯', '১০', '১২', '১৫', '২০', '৩০'];
const List<String> kEnglishNums = ['0', '½', '1', '2', '3', '4', '5', '7', '9', '10', '12', '15', '20', '30'];
const List<String> kDurationUnitsBn = ['দিন', 'সপ্তাহ', 'মাস', 'বছর', 'চলবে'];
const List<String> kDurationUnitsEn = ['days', 'weeks', 'months', 'years', 'Continue'];
const List<String> kScheduleUnitsBn = ['বার', 'বেলা', 'ঘণ্টা পর পর'];
const List<String> kScheduleUnitsEn = ['times/day', 'hourly', 'as needed'];
const List<String> kFollowUpUnits = ['দিন', 'সপ্তাহ', 'মাস', 'days', 'weeks', 'months'];

String _str(dynamic v, [String fallback = '']) => v is String ? v : (v == null ? fallback : v.toString());

class ComplaintItem {
  final String id;
  final String name;
  final String duration;
  final String unit;
  final String note;

  const ComplaintItem({
    required this.id,
    required this.name,
    this.duration = '',
    this.unit = 'days',
    this.note = '',
  });

  ComplaintItem copyWith({String? id, String? name, String? duration, String? unit, String? note}) => ComplaintItem(
        id: id ?? this.id,
        name: name ?? this.name,
        duration: duration ?? this.duration,
        unit: unit ?? this.unit,
        note: note ?? this.note,
      );

  factory ComplaintItem.fromJson(Map<String, dynamic> json, [int index = 0]) => ComplaintItem(
        id: _str(json['id'], 'cc-${DateTime.now().millisecondsSinceEpoch}-$index'),
        name: _str(json['name']),
        duration: _str(json['duration']),
        unit: _str(json['unit'], 'days'),
        note: _str(json['note']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'duration': duration,
        'unit': unit,
        'note': note,
      };
}

class HistoryItem {
  final String id;
  final String category;
  final String name;
  final String duration;
  final String unit;
  final String note;

  const HistoryItem({
    required this.id,
    this.category = 'General',
    required this.name,
    this.duration = '',
    this.unit = 'days',
    this.note = '',
  });

  HistoryItem copyWith({
    String? id,
    String? category,
    String? name,
    String? duration,
    String? unit,
    String? note,
  }) =>
      HistoryItem(
        id: id ?? this.id,
        category: category ?? this.category,
        name: name ?? this.name,
        duration: duration ?? this.duration,
        unit: unit ?? this.unit,
        note: note ?? this.note,
      );

  factory HistoryItem.fromJson(Map<String, dynamic> json, [int index = 0]) => HistoryItem(
        id: _str(json['id'], 'h-${DateTime.now().millisecondsSinceEpoch}-$index'),
        category: _str(json['category'], 'General'),
        name: _str(json['name']),
        duration: _str(json['duration']),
        unit: _str(json['unit'], 'days'),
        note: _str(json['note']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'name': name,
        'duration': duration,
        'unit': unit,
        'note': note,
      };
}

class GeneralExamState {
  final String systolic;
  final String diastolic;
  final String pulse;
  final String pulseUnit;
  final String pulseRhythm;
  final String temperature;
  final String tempUnit;
  final String weight;
  final String weightUnit;
  final bool showWeight;
  final String heightFeet;
  final String heightInch;
  final String heightUnit;
  final bool showHeight;
  final List<String> observations;
  final String customNote;

  const GeneralExamState({
    this.systolic = '',
    this.diastolic = '',
    this.pulse = '',
    this.pulseUnit = 'BPM',
    this.pulseRhythm = '',
    this.temperature = '',
    this.tempUnit = '°F',
    this.weight = '',
    this.weightUnit = 'kg',
    this.showWeight = true,
    this.heightFeet = '',
    this.heightInch = '',
    this.heightUnit = 'ft',
    this.showHeight = true,
    this.observations = const [],
    this.customNote = '',
  });

  GeneralExamState copyWith({
    String? systolic,
    String? diastolic,
    String? pulse,
    String? pulseUnit,
    String? pulseRhythm,
    String? temperature,
    String? tempUnit,
    String? weight,
    String? weightUnit,
    bool? showWeight,
    String? heightFeet,
    String? heightInch,
    String? heightUnit,
    bool? showHeight,
    List<String>? observations,
    String? customNote,
  }) =>
      GeneralExamState(
        systolic: systolic ?? this.systolic,
        diastolic: diastolic ?? this.diastolic,
        pulse: pulse ?? this.pulse,
        pulseUnit: pulseUnit ?? this.pulseUnit,
        pulseRhythm: pulseRhythm ?? this.pulseRhythm,
        temperature: temperature ?? this.temperature,
        tempUnit: tempUnit ?? this.tempUnit,
        weight: weight ?? this.weight,
        weightUnit: weightUnit ?? this.weightUnit,
        showWeight: showWeight ?? this.showWeight,
        heightFeet: heightFeet ?? this.heightFeet,
        heightInch: heightInch ?? this.heightInch,
        heightUnit: heightUnit ?? this.heightUnit,
        showHeight: showHeight ?? this.showHeight,
        observations: observations ?? this.observations,
        customNote: customNote ?? this.customNote,
      );

  factory GeneralExamState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GeneralExamState();
    return GeneralExamState(
      systolic: _str(json['systolic']),
      diastolic: _str(json['diastolic']),
      pulse: _str(json['pulse']),
      pulseUnit: _str(json['pulseUnit'], 'BPM'),
      pulseRhythm: _str(json['pulseRhythm']),
      temperature: _str(json['temperature']),
      tempUnit: _str(json['tempUnit'], '°F'),
      weight: _str(json['weight']),
      weightUnit: _str(json['weightUnit'], 'kg'),
      showWeight: json['showWeight'] as bool? ?? true,
      heightFeet: _str(json['heightFeet']),
      heightInch: _str(json['heightInch']),
      heightUnit: _str(json['heightUnit'], 'ft'),
      showHeight: json['showHeight'] as bool? ?? true,
      observations: (json['observations'] as List? ?? [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      customNote: _str(json['customNote']),
    );
  }

  Map<String, dynamic> toJson() => {
        'systolic': systolic,
        'diastolic': diastolic,
        'pulse': pulse,
        'pulseUnit': pulseUnit,
        'pulseRhythm': pulseRhythm,
        'temperature': temperature,
        'tempUnit': tempUnit,
        'weight': weight,
        'weightUnit': weightUnit,
        'showWeight': showWeight,
        'heightFeet': heightFeet,
        'heightInch': heightInch,
        'heightUnit': heightUnit,
        'showHeight': showHeight,
        'observations': observations,
        'customNote': customNote,
      };

  List<String> get summaryLines {
    final lines = <String>[];
    if (systolic.isNotEmpty || diastolic.isNotEmpty) {
      lines.add('BP: ${systolic.isEmpty ? '—' : systolic}/${diastolic.isEmpty ? '—' : diastolic} mm Hg');
    }
    if (pulse.isNotEmpty) {
      lines.add('Pulse: $pulse $pulseUnit${pulseRhythm.isNotEmpty ? ' ($pulseRhythm)' : ''}');
    }
    if (temperature.isNotEmpty) {
      lines.add('Temp: $temperature $tempUnit');
    }
    if (showWeight && weight.isNotEmpty) {
      lines.add('Weight: $weight $weightUnit');
    }
    if (showHeight && (heightFeet.isNotEmpty || heightInch.isNotEmpty)) {
      lines.add(heightUnit == 'ft'
          ? "Height: ${heightFeet.isEmpty ? '0' : heightFeet}' ${heightInch.isEmpty ? '0' : heightInch}\""
          : 'Height: $heightFeet cm');
    }
    lines.addAll(observations);
    if (customNote.trim().isNotEmpty) lines.add(customNote.trim());
    return lines;
  }
}

class DiagnosisItem {
  final String id;
  final String name;
  final bool query;
  final String duration;
  final String unit;
  final String note;

  const DiagnosisItem({
    required this.id,
    required this.name,
    this.query = false,
    this.duration = '',
    this.unit = 'days',
    this.note = '',
  });

  DiagnosisItem copyWith({
    String? id,
    String? name,
    bool? query,
    String? duration,
    String? unit,
    String? note,
  }) =>
      DiagnosisItem(
        id: id ?? this.id,
        name: name ?? this.name,
        query: query ?? this.query,
        duration: duration ?? this.duration,
        unit: unit ?? this.unit,
        note: note ?? this.note,
      );

  factory DiagnosisItem.fromJson(Map<String, dynamic> json, [int index = 0]) => DiagnosisItem(
        id: _str(json['id'], 'dx-${DateTime.now().millisecondsSinceEpoch}-$index'),
        name: _str(json['name']),
        query: json['query'] == true,
        duration: _str(json['duration']),
        unit: _str(json['unit'], 'days'),
        note: _str(json['note']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'query': query,
        'duration': duration,
        'unit': unit,
        'note': note,
      };
}

class InvestigationItem {
  final String id;
  final String name;
  final String instruction;
  final String result;

  const InvestigationItem({
    required this.id,
    required this.name,
    this.instruction = '',
    this.result = '',
  });

  InvestigationItem copyWith({String? id, String? name, String? instruction, String? result}) => InvestigationItem(
        id: id ?? this.id,
        name: name ?? this.name,
        instruction: instruction ?? this.instruction,
        result: result ?? this.result,
      );

  factory InvestigationItem.fromJson(Map<String, dynamic> json, [int index = 0]) => InvestigationItem(
        id: _str(json['id'], 'inv-${DateTime.now().millisecondsSinceEpoch}-$index'),
        name: _str(json['name']),
        instruction: _str(json['instruction']),
        result: _str(json['result']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'instruction': instruction,
        'result': result,
      };
}

class PrescribedMedicine {
  final String id;
  final String brand;
  final String generic;
  final String form;
  final String prefix;
  final String alternativeBrand;
  final String morning;
  final String noon;
  final String night;
  final String route;
  final String unit;
  final String quantity;
  final String quantityUnit;
  final String frequency;
  final String frequencyUnit;
  final String durationValue;
  final String durationUnit;
  final String timing;
  final String remarks;

  const PrescribedMedicine({
    required this.id,
    required this.brand,
    this.generic = '',
    this.form = 'Tablet',
    this.prefix = 'Tab.',
    this.alternativeBrand = '',
    this.morning = '১',
    this.noon = '০',
    this.night = '১',
    this.route = 'SC',
    this.unit = 'টি',
    this.quantity = '১',
    this.quantityUnit = 'চা চামচ',
    this.frequency = '৩',
    this.frequencyUnit = 'বার',
    this.durationValue = '৭',
    this.durationUnit = 'দিন',
    this.timing = 'খাওয়ার পরে',
    this.remarks = '',
  });

  PrescribedMedicine copyWith({
    String? id,
    String? brand,
    String? generic,
    String? form,
    String? prefix,
    String? alternativeBrand,
    String? morning,
    String? noon,
    String? night,
    String? route,
    String? unit,
    String? quantity,
    String? quantityUnit,
    String? frequency,
    String? frequencyUnit,
    String? durationValue,
    String? durationUnit,
    String? timing,
    String? remarks,
  }) =>
      PrescribedMedicine(
        id: id ?? this.id,
        brand: brand ?? this.brand,
        generic: generic ?? this.generic,
        form: form ?? this.form,
        prefix: prefix ?? this.prefix,
        alternativeBrand: alternativeBrand ?? this.alternativeBrand,
        morning: morning ?? this.morning,
        noon: noon ?? this.noon,
        night: night ?? this.night,
        route: route ?? this.route,
        unit: unit ?? this.unit,
        quantity: quantity ?? this.quantity,
        quantityUnit: quantityUnit ?? this.quantityUnit,
        frequency: frequency ?? this.frequency,
        frequencyUnit: frequencyUnit ?? this.frequencyUnit,
        durationValue: durationValue ?? this.durationValue,
        durationUnit: durationUnit ?? this.durationUnit,
        timing: timing ?? this.timing,
        remarks: remarks ?? this.remarks,
      );

  factory PrescribedMedicine.fromJson(Map<String, dynamic> json, [int index = 0]) => PrescribedMedicine(
        id: _str(json['id'], 'med-${DateTime.now().millisecondsSinceEpoch}-$index'),
        brand: _str(json['brand']),
        generic: _str(json['generic']),
        form: _str(json['form'], 'Tablet'),
        prefix: _str(json['prefix']),
        alternativeBrand: _str(json['alternativeBrand']),
        morning: _str(json['morning'], '১'),
        noon: _str(json['noon'], '০'),
        night: _str(json['night'], '১'),
        route: _str(json['route'], 'SC'),
        unit: _str(json['unit'], 'টি'),
        quantity: _str(json['quantity'], '১'),
        quantityUnit: _str(json['quantityUnit'], 'চা চামচ'),
        frequency: _str(json['frequency'], '৩'),
        frequencyUnit: _str(json['frequencyUnit'], 'বার'),
        durationValue: _str(json['durationValue'], '৭'),
        durationUnit: _str(json['durationUnit'], 'দিন'),
        timing: _str(json['timing']),
        remarks: _str(json['remarks']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'brand': brand,
        'generic': generic,
        'form': form,
        'prefix': prefix,
        'alternativeBrand': alternativeBrand,
        'morning': morning,
        'noon': noon,
        'night': night,
        'route': route,
        'unit': unit,
        'quantity': quantity,
        'quantityUnit': quantityUnit,
        'frequency': frequency,
        'frequencyUnit': frequencyUnit,
        'durationValue': durationValue,
        'durationUnit': durationUnit,
        'timing': timing,
        'remarks': remarks,
      };
}

class AdviceItem {
  final String id;
  final String text;
  final String note;

  const AdviceItem({required this.id, required this.text, this.note = ''});

  AdviceItem copyWith({String? id, String? text, String? note}) => AdviceItem(
        id: id ?? this.id,
        text: text ?? this.text,
        note: note ?? this.note,
      );

  factory AdviceItem.fromJson(Map<String, dynamic> json, [int index = 0]) => AdviceItem(
        id: _str(json['id'], 'adv-${DateTime.now().millisecondsSinceEpoch}-$index'),
        text: _str(json['text']),
        note: _str(json['note']),
      );

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'note': note};
}

class FollowUpState {
  final String date; // YYYY-MM-DD
  final String relativeValue;
  final String relativeUnit;
  final List<String> notes;

  const FollowUpState({
    this.date = '',
    this.relativeValue = '',
    this.relativeUnit = 'দিন',
    this.notes = const [],
  });

  FollowUpState copyWith({
    String? date,
    String? relativeValue,
    String? relativeUnit,
    List<String>? notes,
  }) =>
      FollowUpState(
        date: date ?? this.date,
        relativeValue: relativeValue ?? this.relativeValue,
        relativeUnit: relativeUnit ?? this.relativeUnit,
        notes: notes ?? this.notes,
      );

  factory FollowUpState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const FollowUpState();
    return FollowUpState(
      date: _str(json['date']),
      relativeValue: _str(json['relativeValue']),
      relativeUnit: _str(json['relativeUnit'], 'দিন'),
      notes: (json['notes'] as List? ?? []).map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'relativeValue': relativeValue,
        'relativeUnit': relativeUnit,
        'notes': notes,
      };
}

class PrescriptionPadData {
  final List<ComplaintItem> complaints;
  final List<HistoryItem> histories;
  final GeneralExamState exam;
  final List<DiagnosisItem> diagnoses;
  final List<InvestigationItem> investigations;
  final List<PrescribedMedicine> medicines;
  final List<AdviceItem> advices;
  final FollowUpState followUp;

  const PrescriptionPadData({
    this.complaints = const [],
    this.histories = const [],
    this.exam = const GeneralExamState(),
    this.diagnoses = const [],
    this.investigations = const [],
    this.medicines = const [],
    this.advices = const [],
    this.followUp = const FollowUpState(),
  });

  factory PrescriptionPadData.fromJson(Map<String, dynamic> json) {
    final complaintsList = (json['complaints'] as List? ?? []);
    final historiesList = (json['histories'] as List? ?? []);
    final diagnosesList = (json['diagnoses'] as List? ?? []);
    final investigationsList = (json['investigations'] as List? ?? []);
    final medicinesList = (json['medicines'] as List? ?? []);
    final advicesList = (json['advices'] as List? ?? []);
    return PrescriptionPadData(
      complaints: [
        for (int i = 0; i < complaintsList.length; i++)
          if (complaintsList[i] is Map<String, dynamic>) ComplaintItem.fromJson(complaintsList[i], i),
      ],
      histories: [
        for (int i = 0; i < historiesList.length; i++)
          if (historiesList[i] is Map<String, dynamic>) HistoryItem.fromJson(historiesList[i], i),
      ],
      exam: GeneralExamState.fromJson(json['exam'] is Map<String, dynamic> ? json['exam'] : null),
      diagnoses: [
        for (int i = 0; i < diagnosesList.length; i++)
          if (diagnosesList[i] is Map<String, dynamic>) DiagnosisItem.fromJson(diagnosesList[i], i),
      ],
      investigations: [
        for (int i = 0; i < investigationsList.length; i++)
          if (investigationsList[i] is Map<String, dynamic>) InvestigationItem.fromJson(investigationsList[i], i),
      ],
      medicines: [
        for (int i = 0; i < medicinesList.length; i++)
          if (medicinesList[i] is Map<String, dynamic>) PrescribedMedicine.fromJson(medicinesList[i], i),
      ],
      advices: [
        for (int i = 0; i < advicesList.length; i++)
          if (advicesList[i] is Map<String, dynamic>) AdviceItem.fromJson(advicesList[i], i),
      ],
      followUp: FollowUpState.fromJson(json['followUp'] is Map<String, dynamic> ? json['followUp'] : null),
    );
  }

  Map<String, dynamic> toJson() => {
        'complaints': complaints.map((e) => e.toJson()).toList(),
        'histories': histories.map((e) => e.toJson()).toList(),
        'exam': exam.toJson(),
        'diagnoses': diagnoses.map((e) => e.toJson()).toList(),
        'investigations': investigations.map((e) => e.toJson()).toList(),
        'medicines': medicines.map((e) => e.toJson()).toList(),
        'advices': advices.map((e) => e.toJson()).toList(),
        'followUp': followUp.toJson(),
      };
}

class KycFileItem {
  final int fileId;
  final String name;

  const KycFileItem({required this.fileId, required this.name});

  bool get isImage => RegExp(r'\.(jpe?g|png|webp|gif|bmp)$', caseSensitive: false).hasMatch(name);

  factory KycFileItem.fromJson(Map<String, dynamic> json) => KycFileItem(
        fileId: (json['file_id'] as num?)?.toInt() ?? 0,
        name: _str(json['name']),
      );
}

class DoctorKycDocuments {
  final KycFileItem? cv;
  final KycFileItem? nidFront;
  final KycFileItem? nidBack;
  final List<KycFileItem> educationalCertificates;
  final List<KycFileItem> trainingCertificates;

  const DoctorKycDocuments({
    this.cv,
    this.nidFront,
    this.nidBack,
    this.educationalCertificates = const [],
    this.trainingCertificates = const [],
  });

  int get totalCount =>
      (cv != null && cv!.fileId > 0 ? 1 : 0) +
      (nidFront != null && nidFront!.fileId > 0 ? 1 : 0) +
      (nidBack != null && nidBack!.fileId > 0 ? 1 : 0) +
      educationalCertificates.length +
      trainingCertificates.length;

  factory DoctorKycDocuments.fromJson(Map<String, dynamic> json) => DoctorKycDocuments(
        cv: json['cv'] is Map<String, dynamic> ? KycFileItem.fromJson(json['cv']) : null,
        nidFront: json['nid_front'] is Map<String, dynamic> ? KycFileItem.fromJson(json['nid_front']) : null,
        nidBack: json['nid_back'] is Map<String, dynamic> ? KycFileItem.fromJson(json['nid_back']) : null,
        educationalCertificates: (json['educational_certificates'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(KycFileItem.fromJson)
            .where((f) => f.fileId > 0)
            .toList(),
        trainingCertificates: (json['training_certificates'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(KycFileItem.fromJson)
            .where((f) => f.fileId > 0)
            .toList(),
      );
}

class DoctorProfile {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? photo;
  final String? designation;
  final String? qualifications;
  final String? bmdcNumber;
  final String? referralCode;
  final String? consultationMode;
  final num consultationFee;
  final int? experienceYears;
  final String? bio;
  final List<String> availableDays;
  final Map<String, List<Map<String, String>>> dayTimeSlots;
  final int? specialtyId;
  final String? specialtyName;
  final String? providerCode;
  final String? serviceArea;
  final String? currentHospital;
  final String? nidNumber;
  final String? payoutMethod;
  final String? bkashNumber;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNumber;
  final String? bankBranch;
  final DoctorKycDocuments? kycDocuments;

  const DoctorProfile({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.photo,
    this.designation,
    this.qualifications,
    this.bmdcNumber,
    this.referralCode,
    this.consultationMode,
    this.consultationFee = 0,
    this.experienceYears,
    this.bio,
    this.availableDays = const [],
    this.dayTimeSlots = const {},
    this.specialtyId,
    this.specialtyName,
    this.providerCode,
    this.serviceArea,
    this.currentHospital,
    this.nidNumber,
    this.payoutMethod,
    this.bkashNumber,
    this.bankName,
    this.bankAccountName,
    this.bankAccountNumber,
    this.bankBranch,
    this.kycDocuments,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['day_time_slots'];
    final parsedSlots = <String, List<Map<String, String>>>{};
    if (rawSlots is Map) {
      rawSlots.forEach((k, v) {
        if (v is List) {
          parsedSlots[k.toString()] = v
              .whereType<Map>()
              .map((m) => {'start': _str(m['start']), 'end': _str(m['end'])})
              .toList();
        }
      });
    }
    final specialty = json['specialty'] is Map<String, dynamic> ? json['specialty'] as Map<String, dynamic> : null;
    final provider = json['provider'] is Map<String, dynamic> ? json['provider'] as Map<String, dynamic> : null;
    final rawKyc = provider?['kyc_documents'];

    return DoctorProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: _str(json['name']),
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      photo: json['photo'] as String?,
      designation: json['designation'] as String?,
      qualifications: json['qualifications'] as String?,
      bmdcNumber: json['bmdc_number'] as String?,
      referralCode: json['referral_code'] as String?,
      consultationMode: json['consultation_mode'] as String?,
      consultationFee: json['consultation_fee'] is num
          ? json['consultation_fee'] as num
          : num.tryParse(_str(json['consultation_fee'])) ?? 0,
      experienceYears: (json['experience_years'] as num?)?.toInt(),
      bio: json['bio'] as String?,
      availableDays: (json['available_days'] as List? ?? []).map((e) => e.toString()).toList(),
      dayTimeSlots: parsedSlots,
      specialtyId: (specialty?['id'] as num?)?.toInt() ?? (json['specialty_id'] as num?)?.toInt(),
      specialtyName: specialty?['name'] as String?,
      providerCode: provider?['provider_code'] as String?,
      serviceArea: provider?['service_area'] as String?,
      currentHospital: provider?['current_hospital'] as String?,
      nidNumber: provider?['nid_number'] as String?,
      payoutMethod: provider?['payout_method'] as String?,
      bkashNumber: provider?['bkash_number'] as String?,
      bankName: provider?['bank_name'] as String?,
      bankAccountName: provider?['bank_account_name'] as String?,
      bankAccountNumber: provider?['bank_account_number'] as String?,
      bankBranch: provider?['bank_branch'] as String?,
      kycDocuments: rawKyc is Map<String, dynamic> ? DoctorKycDocuments.fromJson(rawKyc) : null,
    );
  }

  String get visitingSummary {
    final days = availableDays.isNotEmpty ? availableDays.join(', ') : 'Sat – Thu';
    if (dayTimeSlots.isNotEmpty) {
      final firstList = dayTimeSlots.values.first;
      if (firstList.isNotEmpty) {
        final start = firstList.first['start'] ?? '';
        final end = firstList.first['end'] ?? '';
        if (start.isNotEmpty && end.isNotEmpty) {
          return '$days ($start – $end)';
        }
      }
    }
    return '$days (10:00 AM – 05:00 PM)';
  }

  String? get photoUrl {
    final p = photo?.trim();
    if (p == null || p.isEmpty) return null;
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    final uri = Uri.parse(AppConfig.apiBaseUrl);
    final origin = '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
    return p.startsWith('/') ? '$origin$p' : '$origin/$p';
  }

  String hospitalOrChamber(Map<String, String> site) =>
      currentHospital?.isNotEmpty == true
          ? currentHospital!
          : (serviceArea?.isNotEmpty == true
              ? serviceArea!
              : (site['address']?.isNotEmpty == true ? site['address']! : 'Swasti Health Consultation Center, Dhaka'));
}

class DoctorPatient {
  final int id;
  final String patientCode;
  final String name;
  final String phone;
  final String? gender;
  final String? dateOfBirth;
  final String? address;
  final String? medicalAlerts;

  const DoctorPatient({
    required this.id,
    required this.patientCode,
    required this.name,
    required this.phone,
    this.gender,
    this.dateOfBirth,
    this.address,
    this.medicalAlerts,
  });

  factory DoctorPatient.fromJson(Map<String, dynamic> json) => DoctorPatient(
        id: (json['id'] as num?)?.toInt() ?? 0,
        patientCode: _str(json['patient_code']),
        name: _str(json['name']),
        phone: _str(json['phone']),
        gender: json['gender'] as String?,
        dateOfBirth: json['date_of_birth'] as String?,
        address: json['address'] as String?,
        medicalAlerts: json['medical_alerts'] as String?,
      );

  String? get ageDisplay => calcAge(dateOfBirth);
}

class BookingRxSummary {
  final int id;
  final int bookingId;
  final String prescriptionCode;
  final String status;

  const BookingRxSummary({
    required this.id,
    required this.bookingId,
    required this.prescriptionCode,
    required this.status,
  });

  factory BookingRxSummary.fromJson(Map<String, dynamic> json) => BookingRxSummary(
        id: (json['id'] as num?)?.toInt() ?? 0,
        bookingId: (json['booking_id'] as num?)?.toInt() ?? 0,
        prescriptionCode: _str(json['prescription_code']),
        status: _str(json['status'], 'final'),
      );
}

class DoctorAppointment {
  final int id;
  final String bookingCode;
  final int? patientId;
  final String name;
  final String phone;
  final String type;
  final String serviceType;
  final String status;
  final String? preferredDate;
  final String? preferredTime;
  final String? notes;
  final String? createdAt;
  final DoctorPatient? patient;
  final List<BookingRxSummary> prescriptions;

  const DoctorAppointment({
    required this.id,
    required this.bookingCode,
    this.patientId,
    required this.name,
    required this.phone,
    required this.type,
    required this.serviceType,
    required this.status,
    this.preferredDate,
    this.preferredTime,
    this.notes,
    this.createdAt,
    this.patient,
    this.prescriptions = const [],
  });

  factory DoctorAppointment.fromJson(Map<String, dynamic> json) => DoctorAppointment(
        id: (json['id'] as num?)?.toInt() ?? 0,
        bookingCode: _str(json['booking_code']),
        patientId: (json['patient_id'] as num?)?.toInt(),
        name: _str(json['name']),
        phone: _str(json['phone']),
        type: _str(json['type']),
        serviceType: _str(json['service_type']),
        status: _str(json['status']),
        preferredDate: json['preferred_date'] as String?,
        preferredTime: json['preferred_time'] as String?,
        notes: json['notes'] as String?,
        createdAt: json['created_at'] as String?,
        patient: json['patient'] is Map<String, dynamic> ? DoctorPatient.fromJson(json['patient']) : null,
        prescriptions: (json['prescriptions'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(BookingRxSummary.fromJson)
            .toList(),
      );
}

class SavedMedicineRow {
  final String name;
  final String dosage;
  final String duration;
  final String instructions;

  const SavedMedicineRow({
    required this.name,
    this.dosage = '',
    this.duration = '',
    this.instructions = '',
  });

  factory SavedMedicineRow.fromJson(Map<String, dynamic> json) => SavedMedicineRow(
        name: _str(json['name']),
        dosage: _str(json['dosage']),
        duration: _str(json['duration']),
        instructions: _str(json['instructions']),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'dosage': dosage,
        'duration': duration,
        'instructions': instructions,
      };
}

class DoctorPrescription {
  final int id;
  final String prescriptionCode;
  final int doctorId;
  final int patientId;
  final int? bookingId;
  final String? chiefComplaints;
  final String? history;
  final Map<String, String> vitals;
  final String? examinations;
  final String? diagnosis;
  final List<SavedMedicineRow> medicines;
  final String? investigations;
  final String? advice;
  final String? followUpDate;
  final String? followUpNotes;
  final String status;
  final PrescriptionPadData? padData;
  final String createdAt;
  final DoctorPatient? patient;
  final String? bookingCode;
  final DoctorProfile? doctor;

  const DoctorPrescription({
    required this.id,
    required this.prescriptionCode,
    required this.doctorId,
    required this.patientId,
    this.bookingId,
    this.chiefComplaints,
    this.history,
    this.vitals = const {},
    this.examinations,
    this.diagnosis,
    this.medicines = const [],
    this.investigations,
    this.advice,
    this.followUpDate,
    this.followUpNotes,
    this.status = 'final',
    this.padData,
    required this.createdAt,
    this.patient,
    this.bookingCode,
    this.doctor,
  });

  bool get isDraft => status == 'draft';

  factory DoctorPrescription.fromJson(Map<String, dynamic> json) {
    final rawVitals = json['vitals'];
    final vitalsMap = <String, String>{};
    if (rawVitals is Map) {
      rawVitals.forEach((k, v) {
        if (v != null && v.toString().trim().isNotEmpty) {
          vitalsMap[k.toString()] = v.toString();
        }
      });
    }
    final booking = json['booking'] is Map<String, dynamic> ? json['booking'] as Map<String, dynamic> : null;
    return DoctorPrescription(
      id: (json['id'] as num?)?.toInt() ?? 0,
      prescriptionCode: _str(json['prescription_code']),
      doctorId: (json['doctor_id'] as num?)?.toInt() ?? 0,
      patientId: (json['patient_id'] as num?)?.toInt() ?? 0,
      bookingId: (json['booking_id'] as num?)?.toInt(),
      chiefComplaints: json['chief_complaints'] as String?,
      history: json['history'] as String?,
      vitals: vitalsMap,
      examinations: json['examinations'] as String?,
      diagnosis: json['diagnosis'] as String?,
      medicines: (json['medicines'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(SavedMedicineRow.fromJson)
          .toList(),
      investigations: json['investigations'] as String?,
      advice: json['advice'] as String?,
      followUpDate: json['follow_up_date'] as String?,
      followUpNotes: json['follow_up_notes'] as String?,
      status: _str(json['status'], 'final'),
      padData: json['pad_data'] is Map<String, dynamic> ? PrescriptionPadData.fromJson(json['pad_data']) : null,
      createdAt: _str(json['created_at']),
      patient: json['patient'] is Map<String, dynamic> ? DoctorPatient.fromJson(json['patient']) : null,
      bookingCode: booking?['booking_code'] as String?,
      doctor: json['doctor'] is Map<String, dynamic> ? DoctorProfile.fromJson(json['doctor']) : null,
    );
  }
}

class DbPrescriptionTemplate {
  final int id;
  final String name;
  final PrescriptionPadData padData;
  final String? createdAt;

  const DbPrescriptionTemplate({
    required this.id,
    required this.name,
    required this.padData,
    this.createdAt,
  });

  factory DbPrescriptionTemplate.fromJson(Map<String, dynamic> json) => DbPrescriptionTemplate(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: _str(json['name']),
        padData: json['pad_data'] is Map<String, dynamic>
            ? PrescriptionPadData.fromJson(json['pad_data'])
            : const PrescriptionPadData(),
        createdAt: json['created_at'] as String?,
      );
}

class DoctorAffiliateSummary {
  final String affiliateCode;
  final String status;
  final double doctorBonusAmount;
  final double nurseBonusAmount;
  final int approvedDoctors;
  final int approvedNurses;
  final int pendingReferrals;
  final double totalEarned;
  final double unpaidBalance;
  final double totalPaid;

  const DoctorAffiliateSummary({
    required this.affiliateCode,
    this.status = 'approved',
    this.doctorBonusAmount = 0,
    this.nurseBonusAmount = 0,
    this.approvedDoctors = 0,
    this.approvedNurses = 0,
    this.pendingReferrals = 0,
    this.totalEarned = 0,
    this.unpaidBalance = 0,
    this.totalPaid = 0,
  });

  factory DoctorAffiliateSummary.fromJson(Map<String, dynamic> json) => DoctorAffiliateSummary(
        affiliateCode: _str(json['affiliate_code']),
        status: _str(json['status'], 'approved'),
        doctorBonusAmount: (json['doctor_bonus_amount'] as num?)?.toDouble() ?? 0,
        nurseBonusAmount: (json['nurse_bonus_amount'] as num?)?.toDouble() ?? 0,
        approvedDoctors: (json['approved_doctors'] as num?)?.toInt() ?? 0,
        approvedNurses: (json['approved_nurses'] as num?)?.toInt() ?? 0,
        pendingReferrals: (json['pending_referrals'] as num?)?.toInt() ?? 0,
        totalEarned: (json['total_earned'] as num?)?.toDouble() ?? 0,
        unpaidBalance: (json['unpaid_balance'] as num?)?.toDouble() ?? 0,
        totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
      );
}

class DoctorPortalData {
  final DoctorProfile doctor;
  final List<DoctorPatient> patients;
  final List<DoctorPrescription> prescriptions;
  final List<DoctorAppointment> appointments;
  final List<DbPrescriptionTemplate> templates;
  final List<Specialty> specialties;
  final Map<String, String> site;
  final DoctorAffiliateSummary? affiliateSummary;

  const DoctorPortalData({
    required this.doctor,
    required this.patients,
    required this.prescriptions,
    required this.appointments,
    required this.templates,
    this.specialties = const [],
    required this.site,
    this.affiliateSummary,
  });

  factory DoctorPortalData.fromJson(Map<String, dynamic> json) {
    final rawSite = json['site'];
    final siteMap = <String, String>{};
    if (rawSite is Map) {
      rawSite.forEach((k, v) {
        if (v != null) siteMap[k.toString()] = v.toString();
      });
    }
    return DoctorPortalData(
      doctor: DoctorProfile.fromJson(json['doctor'] as Map<String, dynamic>),
      patients: (json['patients'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DoctorPatient.fromJson)
          .toList(),
      prescriptions: (json['prescriptions'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DoctorPrescription.fromJson)
          .toList(),
      appointments: (json['appointments'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DoctorAppointment.fromJson)
          .toList(),
      templates: (json['templates'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DbPrescriptionTemplate.fromJson)
          .toList(),
      specialties: (json['specialties'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(Specialty.fromJson)
          .toList(),
      site: siteMap,
      affiliateSummary: json['affiliate_summary'] is Map<String, dynamic>
          ? DoctorAffiliateSummary.fromJson(json['affiliate_summary'] as Map<String, dynamic>)
          : null,
    );
  }
}

class PrescriptionPrintData {
  final DoctorPrescription prescription;
  final Map<String, String> site;

  const PrescriptionPrintData({required this.prescription, required this.site});
}

String? calcAge(String? dob) {
  if (dob == null || dob.trim().isEmpty) return null;
  final parsed = DateTime.tryParse(dob);
  if (parsed == null) return null;
  final diffDays = DateTime.now().difference(parsed).inDays;
  final years = (diffDays / 365.25).floor();
  return (years >= 0 && years <= 130) ? '$years yrs' : null;
}

String doctorInitials(String name) {
  final cleaned = name.replaceFirst(RegExp(r'^Dr\.?\s*', caseSensitive: false), '').trim();
  final parts = cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).toList();
  if (parts.isEmpty) return 'DR';
  return parts.map((w) => w[0].toUpperCase()).join();
}
