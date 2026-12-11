import '../../models/doctor_portal.dart';

/// Complete clinical catalog, built-in templates, language converters, and
/// serialization helpers mirroring `resources/js/components/doctor/rx-catalog.ts`
/// on the Swasti Health web portal.

class NamedGroup {
  final String name;
  final List<String> items;
  const NamedGroup(this.name, this.items);
}

class MedicineCatalogEntry {
  final String id;
  final String brand;
  final String strength;
  final String form;
  final String generic;
  final String prefix;
  final List<String>? defaultSchedule;
  final String? defaultRoute;
  final String? defaultUnit;
  final String? defaultQty;
  final String? defaultQtyUnit;
  final String? defaultFreq;
  final String? defaultFreqUnit;
  final String? defaultDuration;
  final String? defaultDurationUnit;
  final String? defaultTiming;

  const MedicineCatalogEntry({
    required this.id,
    required this.brand,
    required this.strength,
    required this.form,
    required this.generic,
    required this.prefix,
    this.defaultSchedule,
    this.defaultRoute,
    this.defaultUnit,
    this.defaultQty,
    this.defaultQtyUnit,
    this.defaultFreq,
    this.defaultFreqUnit,
    this.defaultDuration,
    this.defaultDurationUnit,
    this.defaultTiming,
  });

  String get fullBrand => strength.isNotEmpty ? '$brand $strength' : brand;
}

class BuiltinPadTemplate {
  final String id;
  final String name;
  final PrescriptionPadData padData;
  final int? dbId;

  const BuiltinPadTemplate({
    required this.id,
    required this.name,
    required this.padData,
    this.dbId,
  });
}

class FormattedMedicine {
  final String title;
  final String dosage;
  final String duration;
  final String instructions;

  const FormattedMedicine({
    required this.title,
    required this.dosage,
    required this.duration,
    required this.instructions,
  });
}

const List<String> kChiefComplaints = [
  'Knee Pain (LT)',
  'Vomiting',
  'Lower back pain',
  'Fever',
  'Weakness',
  'Headache',
  'Shortness of breath',
  'Dizziness',
  'Cold',
  'Chest pain on exertion',
  'Feverish',
  'Anaemia',
  'G. Weakness',
  'Palpitation',
  'Fluctuation of BP',
  'Nausea',
  'Body aches',
  'Gastric',
  'Anorexia',
  'Constipation',
  'Known Case of Diabetes Mellitus',
  'Pain- Rectal',
  'Restlessness',
  'Cough',
  'Sore throat',
  'Abdominal pain',
  'Loose motion',
  'Burning micturition',
  'Joint pain',
  'Insomnia',
];

const List<NamedGroup> kChiefComplaintGroups = [
  NamedGroup('Viral / Fever', ['Fever', 'Body aches', 'Headache', 'Weakness', 'Cold']),
  NamedGroup('Cardiac / BP', ['Chest pain on exertion', 'Palpitation', 'Shortness of breath', 'Fluctuation of BP']),
  NamedGroup('GI / Gastric', ['Gastric', 'Nausea', 'Vomiting', 'Anorexia', 'Abdominal pain']),
  NamedGroup('Musculoskeletal', ['Lower back pain', 'Knee Pain (LT)', 'Joint pain', 'Weakness']),
  NamedGroup('Respiratory', ['Cough', 'Shortness of breath', 'Cold', 'Sore throat']),
];

const Map<String, List<String>> kHistoryOptions = {
  'General': [
    'HTN',
    'Asthma',
    'DM',
    'SMOKER',
    'CKD',
    'PUD',
    'Allergy',
    'Cold allergy',
    'Covid 19+ve',
    'NSTEMI',
    'Dengue Fever',
    'Dengue NS1 Positive',
    'Lap Hysterectomy',
    'Dyslipidemia',
    'Septal wall hypokinesia',
    'Dust allergy',
    'IHD/CAD',
    'COPD',
    'Hypothyroidism',
    'Notes',
  ],
  'Drug': [
    'On Antihypertensive',
    'On Oral Hypoglycemic (OHA)',
    'On Insulin',
    'On Aspirin / Clopidogrel',
    'On Statin',
    'On Inhaler',
    'NSAID Allergy',
    'Penicillin Allergy',
    'Sulfa Drug Allergy',
    'On Steroid',
  ],
  'Investigation': [
    'ECG: Normal',
    'ECG: LVH',
    'Echo: EF 60%',
    'CxR: Normal',
    'HbA1C Elevated',
    'S. Creatinine Elevated',
    'Fatty Liver Grade I',
    'Dengue NS1 Positive',
  ],
  'Personal': [
    'Non-Smoker',
    'Ex-Smoker',
    'Smoker',
    'Betel Nut Chewer',
    'Sedentary Lifestyle',
    'Regular Exercise',
    'Normal Sleep',
    'Disturbed Sleep',
  ],
  'Family': [
    'F/H of HTN',
    'F/H of DM',
    'F/H of IHD',
    'F/H of Asthma',
    'F/H of Stroke',
    'F/H of Malignancy',
    'No Significant Family History',
  ],
  'Others': [
    'H/O Hospitalization',
    'H/O Surgery',
    'H/O Blood Transfusion',
    'Pregnant',
    'Lactating Mother',
    'Immunized',
  ],
};

const List<String> kObservationOptions = [
  'Anaemia: Absent',
  'Anaemia: Mild (+)',
  'Jaundice: Absent',
  'Cyanosis: Absent',
  'Clubbing: Absent',
  'Oedema: Absent',
  'Oedema: Pedal (+)',
  'Dehydration: Absent',
  'JVP: Not Raised',
  'Lungs: Clear, Vesicular Breath Sound',
  'Lungs: Rhonchi (+)',
  'Lungs: Crepitations (+)',
  'Heart: S1 + S2 + 0',
  'Abdomen: Soft, Non-tender',
  'Epigastric Tenderness (+)',
  'Thyroid: Not Enlarged',
];

const List<NamedGroup> kObservationGroups = [
  NamedGroup('Normal General Exam', [
    'Anaemia: Absent',
    'Jaundice: Absent',
    'Cyanosis: Absent',
    'Oedema: Absent',
    'Dehydration: Absent',
  ]),
  NamedGroup('Normal Cardiorespiratory', [
    'Lungs: Clear, Vesicular Breath Sound',
    'Heart: S1 + S2 + 0',
    'JVP: Not Raised',
  ]),
  NamedGroup('Normal Abdomen', ['Abdomen: Soft, Non-tender']),
];

const List<String> kDiagnosisOptions = [
  'HTN',
  'Allergic Rhinitis',
  'Hyper Tension',
  'DM',
  'IHD',
  'FEVER UNDER EVALUATION',
  'Suspected COVID 19',
  'Tonsil',
  'Virus fever',
  'Surgical Extraction',
  'Dengue',
  'Dengue Fever',
  'Dyslipidemia',
  'Back pain',
  'Post Dengue Syndrome',
  'Fever',
  'Cold',
  'COVID 19 Suspect',
  'GERD',
  'TB',
  'Dyspepsia',
  'Bronchiectasis',
  'Post COVID Syndrome',
  'Acute Viral URI',
  'Bronchial Asthma',
  'Acid Peptic Disease (APD)',
  'UTI',
  'Hypothyroidism',
  'Osteoarthritis',
  'Migraine',
];

const List<NamedGroup> kDiagnosisGroups = [
  NamedGroup('Metabolic / Chronic', ['HTN', 'DM', 'Dyslipidemia']),
  NamedGroup('Cardiac', ['HTN', 'IHD', 'Dyslipidemia']),
  NamedGroup('Fever / Infection', ['Virus fever', 'Dengue Fever', 'FEVER UNDER EVALUATION']),
  NamedGroup('GI Disorders', ['GERD', 'Dyspepsia', 'Acid Peptic Disease (APD)']),
  NamedGroup('Respiratory', ['Allergic Rhinitis', 'Bronchial Asthma', 'Bronchiectasis']),
];

const List<String> kInvestigationOptions = [
  'CBC',
  'CxR(P/A view)',
  'S.TSH',
  'S. Creatinine',
  'PPBS',
  'HRCT- Chest',
  'Urine R/M/E',
  'RBS',
  'ECG',
  'SGPT',
  'FBS & 2HABF',
  'Urine R/E',
  'LDH',
  'S. Electrolyte',
  'Echo Cardiogram - Color Doppler',
  'CT Scan',
  'HbA1C',
  'S. Uric Acid',
  'Urine for C/S',
  'USG KUB with MCC & PVR',
  'Uroflowmetry',
  'Lipid Profile (Fasting)',
  'CRP',
  'Dengue NS1 Antigen',
  'USG of Whole Abdomen',
  'S. Bilirubin',
  'FT4',
  'Vitamin D (25-OH)',
];

const List<NamedGroup> kInvestigationGroups = [
  NamedGroup('Fever / Dengue Panel', ['CBC', 'Dengue NS1 Antigen', 'CRP', 'SGPT']),
  NamedGroup('Diabetic Panel', ['FBS & 2HABF', 'HbA1C', 'S. Creatinine', 'Urine R/M/E']),
  NamedGroup('Cardiac Panel', ['ECG', 'Echo Cardiogram - Color Doppler', 'Lipid Profile (Fasting)', 'S. Electrolyte']),
  NamedGroup('Thyroid Panel', ['S.TSH', 'FT4']),
  NamedGroup('Renal / Uro Panel', ['S. Creatinine', 'Urine R/M/E', 'Urine for C/S', 'USG KUB with MCC & PVR']),
];

const List<MedicineCatalogEntry> kMedicineCatalog = [
  MedicineCatalogEntry(
    id: 'clopid-75',
    brand: 'Clopid',
    strength: '75 mg',
    form: 'Tablet',
    generic: 'Clopidogrel',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'humulin-r',
    brand: 'Humulin R',
    strength: '40 IU/ml',
    form: 'SC Injection',
    generic: 'Human Insulin (Regular)',
    prefix: 'Inj.',
    defaultSchedule: ['১০', '৯', '১০'],
    defaultRoute: 'SC',
    defaultUnit: '±২ unit',
    defaultDuration: '১',
    defaultDurationUnit: 'চলবে',
    defaultTiming: 'খাওয়ার আগে',
  ),
  MedicineCatalogEntry(
    id: 'disopan-05',
    brand: 'Disopan',
    strength: '0.5 mg',
    form: 'Tablet',
    generic: 'Clonazepam',
    prefix: 'Tab.',
    defaultSchedule: ['০', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '৭',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'exium-20',
    brand: 'Exium',
    strength: '20 mg',
    form: 'Capsule',
    generic: 'Esomeprazole',
    prefix: 'Cap.',
    defaultSchedule: ['১', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '১৪',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার আগে',
  ),
  MedicineCatalogEntry(
    id: 'deflacort-6',
    brand: 'Deflacort',
    strength: '6 mg',
    form: 'Tablet',
    generic: 'Deflazacort',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '৭',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'henxit',
    brand: 'Henxit',
    strength: '0.5/10 mg',
    form: 'Tablet',
    generic: 'Flupentixol + Melitracen',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '১৫',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'hepamilk-70',
    brand: 'Hepamilk',
    strength: '70 mg',
    form: 'Capsule',
    generic: 'Silymarin',
    prefix: 'Cap.',
    defaultSchedule: ['১', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'othera-20',
    brand: 'Othera',
    strength: '20 mg',
    form: 'Tablet',
    generic: 'Olmesartan Medoxomil',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'zyrocet-syp',
    brand: 'Zyrocet',
    strength: '5 mg/5 ml',
    form: 'Syrup',
    generic: 'Cetirizine Hydrochloride',
    prefix: 'Syrp.',
    defaultQty: '১',
    defaultQtyUnit: 'চা চামচ',
    defaultFreq: '১',
    defaultFreqUnit: 'বার',
    defaultDuration: '৭',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'bisoren-5',
    brand: 'Bisoren',
    strength: '5 mg',
    form: 'Tablet',
    generic: 'Bisoprolol Fumarate',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'fobunid-100',
    brand: 'Fobunid',
    strength: '100/6 mcg',
    form: 'Inhaler',
    generic: 'Budesonide + Formoterol',
    prefix: 'Inh.',
    defaultSchedule: ['২', '০', '২'],
    defaultUnit: 'পাফ',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'কুলি করবেন',
  ),
  MedicineCatalogEntry(
    id: 'montene-10',
    brand: 'Montene',
    strength: '10 mg',
    form: 'Tablet',
    generic: 'Montelukast',
    prefix: 'Tab.',
    defaultSchedule: ['০', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'esonix-40',
    brand: 'Esonix',
    strength: '40 mg',
    form: 'Tablet',
    generic: 'Esomeprazole',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '১৪',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার আগে',
  ),
  MedicineCatalogEntry(
    id: 'napa-syp',
    brand: 'Napa',
    strength: '120 mg/5 ml',
    form: 'Syrup',
    generic: 'Paracetamol',
    prefix: 'Syrp.',
    defaultQty: '১',
    defaultQtyUnit: 'চা চামচ',
    defaultFreq: '৩',
    defaultFreqUnit: 'বার',
    defaultDuration: '৭',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'napa-500',
    brand: 'Napa',
    strength: '500 mg',
    form: 'Tablet',
    generic: 'Paracetamol',
    prefix: 'Tab.',
    defaultSchedule: ['১', '১', '১'],
    defaultUnit: 'টি',
    defaultDuration: '৫',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'afun-cream',
    brand: 'Afun Cream',
    strength: '1%',
    form: 'Cream',
    generic: 'Clotrimazole (Topical)',
    prefix: '',
    defaultQty: '২',
    defaultQtyUnit: 'বার লাগাবেন',
    defaultFreq: '২',
    defaultFreqUnit: 'বার',
    defaultDuration: '১৫',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'দিনে ২ বার আক্রান্ত স্থানে ব্যবহার করবেন',
  ),
  MedicineCatalogEntry(
    id: 'bizoran-5-20',
    brand: 'Bizoran',
    strength: '5/20 mg',
    form: 'Tablet',
    generic: 'Amlodipine + Olmesartan',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'fexo-120',
    brand: 'Fexo',
    strength: '120 mg',
    form: 'Tablet',
    generic: 'Fexofenadine',
    prefix: 'Tab.',
    defaultSchedule: ['০', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '৭',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'comet-500',
    brand: 'Comet',
    strength: '500 mg',
    form: 'Tablet',
    generic: 'Metformin',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '১'],
    defaultUnit: 'টি',
    defaultDuration: '১',
    defaultDurationUnit: 'মাস',
    defaultTiming: 'খাওয়ার পরে',
  ),
  MedicineCatalogEntry(
    id: 'azith-500',
    brand: 'Azith',
    strength: '500 mg',
    form: 'Tablet',
    generic: 'Azithromycin',
    prefix: 'Tab.',
    defaultSchedule: ['১', '০', '০'],
    defaultUnit: 'টি',
    defaultDuration: '৫',
    defaultDurationUnit: 'দিন',
    defaultTiming: 'খাওয়ার পরে',
  ),
];

const List<NamedGroup> kMedicineBrandGroups = [
  NamedGroup('Fever & Cold', ['napa-500', 'fexo-120', 'exium-20']),
  NamedGroup('Cardiac / HTN', ['clopid-75', 'bisoren-5', 'othera-20']),
  NamedGroup('Gastric / APD', ['exium-20', 'esonix-40']),
  NamedGroup('Asthma / Allergy', ['fobunid-100', 'montene-10', 'zyrocet-syp']),
  NamedGroup('Diabetes Care', ['humulin-r', 'comet-500']),
];

const List<String> kAdviceOptions = [
  // Bangla advices
  'ঠান্ডা, ধুলাবালি এড়িয়ে চলবেন',
  'সময়মত ঔষধ সেবন করুন',
  'রোগীর অবস্থার অবনতি হলে নিকটস্থ হাসপাতালে যোগাযোগ করবেন',
  'দিনে ১০০০ - ১৫০০ মিলি এর বেশি পানি / তরল খাবার খাবেন না',
  'দুধ,দৈ,ডিম, ছোট মাছ, সামুদ্রিক মাছ, মাংস, সবুজ শাক সবজি, মটরশুঁটি, কমলা ইত্যাদি খাবেন',
  'ধুলাবালি থেকে দূরে থাকবেন',
  'উগ্র সুগন্ধি (sent) ব্যবহার করবেন না',
  'পর্যাপ্ত বিশ্রাম নিবেন ও প্রচুর পানি পান করবেন',
  'খাবারে অতিরিক্ত লবণ ও তৈলাক্ত খাবার পরিহার করবেন',
  'প্রতিদিন কমপক্ষে ৩০ মিনিট হাঁটবেন',
  'ধূমপান ও তামাকজাত দ্রব্য সম্পূর্ণ পরিহার করবেন',
  'ডাক্তারের পরামর্শ ছাড়া ঔষধ বন্ধ করবেন না',
  // English advices
  'Take medicines on time as prescribed',
  'Avoid cold drinks, dust, and allergens',
  'Drink plenty of water and take adequate rest',
  'Limit extra salt, sugar, and oily/spicy food',
  'Walk briskly for at least 30 minutes daily',
  'Avoid smoking and tobacco completely',
  'Contact nearest hospital immediately if symptoms worsen',
  'Do not stop prescribed medication without consulting doctor',
  'Maintain balanced nutritious diet (milk, eggs, fish, green vegetables)',
  'Restrict total fluid intake to 1000–1500 ml/day',
];

const List<NamedGroup> kAdviceGroups = [
  NamedGroup('General Care (বাংলা)', [
    'সময়মত ঔষধ সেবন করুন',
    'পর্যাপ্ত বিশ্রাম নিবেন ও প্রচুর পানি পান করবেন',
    'রোগীর অবস্থার অবনতি হলে নিকটস্থ হাসপাতালে যোগাযোগ করবেন',
  ]),
  NamedGroup('General Care (English)', [
    'Take medicines on time as prescribed',
    'Drink plenty of water and take adequate rest',
    'Contact nearest hospital immediately if symptoms worsen',
  ]),
  NamedGroup('Allergy / Asthma (বাংলা + EN)', [
    'ঠান্ডা, ধুলাবালি এড়িয়ে চলবেন',
    'ধুলাবালি থেকে দূরে থাকবেন',
    'Avoid cold drinks, dust, and allergens',
  ]),
  NamedGroup('HTN / Cardiac (বাংলা + EN)', [
    'খাবারে অতিরিক্ত লবণ ও তৈলাক্ত খাবার পরিহার করবেন',
    'প্রতিদিন কমপক্ষে ৩০ মিনিট হাঁটবেন',
    'Limit extra salt, sugar, and oily/spicy food',
    'Walk briskly for at least 30 minutes daily',
  ]),
];

const List<String> kFollowUpPhrases = [
  '১ মাস পর আসবেন।',
  '২ মাস পর আবার আসবেন।',
  'টেস্ট রিপোর্ট নিয়ে আসবেন।',
  'জ্বর বাড়লে অথবা শ্বাসকষ্ট হলে যোগাযোগ করবেন।',
  '৭ দিন পর আবার আসবেন।',
  '১৫ দিন পর রিপোর্টসহ আসবেন।',
  'নির্ধারিত তারিখে আসবেন।',
  'Come for follow-up after 7 days.',
  'Come for follow-up after 15 days.',
  'Come for follow-up after 1 month.',
  'Please bring all investigation reports on next visit.',
  'Visit immediately if fever or shortness of breath worsens.',
  'Follow up on the scheduled date.',
];

int _idCounter = 0;
String nextRxId(String prefix) {
  _idCounter++;
  return '$prefix-${DateTime.now().millisecondsSinceEpoch}-$_idCounter';
}

PrescribedMedicine createMedicineFromCatalog(MedicineCatalogEntry entry) {
  return PrescribedMedicine(
    id: nextRxId(entry.id),
    brand: entry.fullBrand,
    generic: entry.generic,
    form: entry.form,
    prefix: entry.prefix,
    morning: entry.defaultSchedule?[0] ?? '১',
    noon: entry.defaultSchedule?[1] ?? '০',
    night: entry.defaultSchedule?[2] ?? '১',
    route: entry.defaultRoute ?? 'SC',
    unit: entry.defaultUnit ?? 'টি',
    quantity: entry.defaultQty ?? '১',
    quantityUnit: entry.defaultQtyUnit ?? (entry.form == 'Cream' ? 'বার লাগাবেন' : 'চা চামচ'),
    frequency: entry.defaultFreq ?? '৩',
    frequencyUnit: entry.defaultFreqUnit ?? 'বার',
    durationValue: entry.defaultDuration ?? '৭',
    durationUnit: entry.defaultDurationUnit ?? 'দিন',
    timing: entry.defaultTiming ?? 'খাওয়ার পরে',
  );
}

MedicineCatalogEntry? findCatalogById(String id) {
  for (final e in kMedicineCatalog) {
    if (e.id == id) return e;
  }
  return null;
}

List<BuiltinPadTemplate> buildBuiltinTemplates() => [
      BuiltinPadTemplate(
        id: 'tpl-viral-fever',
        name: 'Viral Fever / URI (বাংলা + EN)',
        padData: PrescriptionPadData(
          complaints: const [
            ComplaintItem(id: 'cc-1', name: 'Fever', duration: '3', unit: 'days'),
            ComplaintItem(id: 'cc-2', name: 'Body aches', duration: '2', unit: 'days'),
          ],
          diagnoses: const [DiagnosisItem(id: 'dx-1', name: 'Virus fever')],
          investigations: const [InvestigationItem(id: 'inv-1', name: 'CBC')],
          medicines: [
            createMedicineFromCatalog(findCatalogById('napa-500')!),
            createMedicineFromCatalog(findCatalogById('fexo-120')!),
          ],
          advices: const [
            AdviceItem(id: 'adv-1', text: 'সময়মত ঔষধ সেবন করুন'),
            AdviceItem(id: 'adv-2', text: 'পর্যাপ্ত বিশ্রাম নিবেন ও প্রচুর পানি পান করবেন'),
          ],
        ),
      ),
      BuiltinPadTemplate(
        id: 'tpl-htn-cardiac',
        name: 'Hypertension / Cardiac',
        padData: PrescriptionPadData(
          complaints: const [ComplaintItem(id: 'cc-3', name: 'Fluctuation of BP', duration: '1', unit: 'weeks')],
          histories: const [HistoryItem(id: 'h-1', category: 'General', name: 'HTN', unit: 'years')],
          diagnoses: const [DiagnosisItem(id: 'dx-2', name: 'HTN')],
          investigations: const [
            InvestigationItem(id: 'inv-2', name: 'ECG'),
            InvestigationItem(id: 'inv-3', name: 'S. Creatinine'),
          ],
          medicines: [
            createMedicineFromCatalog(findCatalogById('bizoran-5-20')!),
            createMedicineFromCatalog(findCatalogById('clopid-75')!),
          ],
          advices: const [
            AdviceItem(id: 'adv-3', text: 'খাবারে অতিরিক্ত লবণ ও তৈলাক্ত খাবার পরিহার করবেন'),
            AdviceItem(id: 'adv-4', text: 'Walk briskly for at least 30 minutes daily'),
          ],
        ),
      ),
      BuiltinPadTemplate(
        id: 'tpl-gastric',
        name: 'Gastric / Acid Peptic Disease',
        padData: PrescriptionPadData(
          complaints: const [
            ComplaintItem(id: 'cc-4', name: 'Gastric', duration: '5', unit: 'days', note: 'Khawer por'),
            ComplaintItem(id: 'cc-5', name: 'Nausea', duration: '3', unit: 'days'),
          ],
          diagnoses: const [DiagnosisItem(id: 'dx-3', name: 'GERD')],
          medicines: [createMedicineFromCatalog(findCatalogById('exium-20')!)],
          advices: const [
            AdviceItem(id: 'adv-5', text: 'Limit extra salt, sugar, and oily/spicy food'),
            AdviceItem(id: 'adv-6', text: 'সময়মত ঔষধ সেবন করুন'),
          ],
        ),
      ),
    ];

FormattedMedicine formatMedicineDisplay(PrescribedMedicine med) {
  final title = [med.prefix, med.brand].where((s) => s.trim().isNotEmpty).join(' ').trim();
  String dosage;
  if (med.form == 'SC Injection') {
    dosage = '${med.morning} + ${med.noon} + ${med.night} (${med.route}, ${med.unit})';
  } else if (med.form == 'Syrup') {
    dosage = '${med.quantity} ${med.quantityUnit} × ${med.frequency} ${med.frequencyUnit}';
  } else if (med.form == 'Cream') {
    if (med.quantity.isNotEmpty && med.quantity != '0') {
      dosage = '${med.quantity} ${med.quantityUnit}';
    } else if (med.frequency.isNotEmpty && med.frequency != '0') {
      dosage = '${med.frequency} ${med.frequencyUnit}';
    } else {
      dosage = '';
    }
  } else {
    dosage = '${med.morning} + ${med.noon} + ${med.night}${med.unit.isNotEmpty ? ' ${med.unit}' : ''}';
  }

  final duration = (med.durationUnit == 'চলবে' || med.durationUnit == 'Continue')
      ? med.durationUnit
      : [med.durationValue, med.durationUnit].where((s) => s.trim().isNotEmpty).join(' ');

  final instructions = [
    med.timing,
    if (med.alternativeBrand.trim().isNotEmpty) 'Or: ${med.alternativeBrand.trim()}',
    med.remarks,
  ].where((s) => s.trim().isNotEmpty).join(' · ');

  return FormattedMedicine(title: title, dosage: dosage, duration: duration, instructions: instructions);
}

String serializeComplaints(List<ComplaintItem> items) => items.map((it) {
      final dur = it.duration.isNotEmpty
          ? (it.unit == 'long time' ? ' (for long time)' : ' (for ${it.duration} ${it.unit})')
          : (it.unit == 'long time' ? ' (for long time)' : '');
      final note = it.note.trim().isNotEmpty ? ' — ${it.note.trim()}' : '';
      return '${it.name}$dur$note';
    }).join('\n');

String serializeHistory(List<HistoryItem> items) => items.map((it) {
      final dur = it.duration.isNotEmpty ? ' (for ${it.duration} ${it.unit})' : '';
      final note = it.note.trim().isNotEmpty ? ' — ${it.note.trim()}' : '';
      final cat = (it.category.isNotEmpty && it.category != 'General') ? '[${it.category}] ' : '';
      return '$cat${it.name}$dur$note';
    }).join('\n');

({Map<String, String> vitals, String examinations}) serializeExaminations(GeneralExamState exam) {
  final bp = (exam.systolic.isNotEmpty || exam.diastolic.isNotEmpty)
      ? '${exam.systolic.isEmpty ? '—' : exam.systolic}/${exam.diastolic.isEmpty ? '—' : exam.diastolic}'
      : '';
  final pulse = exam.pulse.isNotEmpty
      ? '${exam.pulse}${exam.pulseRhythm.isNotEmpty ? ' (${exam.pulseRhythm})' : ''}'
      : '';
  final temperature = exam.temperature.isNotEmpty ? '${exam.temperature} ${exam.tempUnit}' : '';
  final weight = (exam.showWeight && exam.weight.isNotEmpty) ? '${exam.weight} ${exam.weightUnit}' : '';

  final lines = <String>[];
  if (exam.showHeight && (exam.heightFeet.isNotEmpty || exam.heightInch.isNotEmpty)) {
    lines.add(exam.heightUnit == 'ft'
        ? "Height: ${exam.heightFeet.isEmpty ? '0' : exam.heightFeet}' ${exam.heightInch.isEmpty ? '0' : exam.heightInch}\""
        : 'Height: ${exam.heightFeet} cm');
  }
  lines.addAll(exam.observations);
  if (exam.customNote.trim().isNotEmpty) lines.add(exam.customNote.trim());

  return (
    vitals: {'bp': bp, 'pulse': pulse, 'temperature': temperature, 'weight': weight},
    examinations: lines.join('\n'),
  );
}

String serializeDiagnoses(List<DiagnosisItem> items) => items.map((it) {
      final prefix = it.query ? '? ' : '';
      final dur = it.duration.isNotEmpty ? ' (for ${it.duration} ${it.unit})' : '';
      final note = it.note.trim().isNotEmpty ? ' — ${it.note.trim()}' : '';
      return '$prefix${it.name}$dur$note';
    }).join('\n');

String serializeInvestigations(List<InvestigationItem> items) => items.map((it) {
      final parts = [it.name];
      if (it.instruction.trim().isNotEmpty) parts.add('(${it.instruction.trim()})');
      if (it.result.trim().isNotEmpty) parts.add('[Result: ${it.result.trim()}]');
      return parts.join(' ');
    }).join('\n');

String serializeAdvices(List<AdviceItem> items) => items
    .map((it) => it.note.trim().isNotEmpty ? '${it.text} (${it.note.trim()})' : it.text)
    .join('\n');

const _bnToEn = {'০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4', '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9'};
const _enToBn = {'0': '০', '1': '১', '2': '২', '3': '৩', '4': '৪', '5': '৫', '6': '৬', '7': '৭', '8': '৮', '9': '৯'};

String convertDigits(String value, {required bool toBangla}) {
  final map = toBangla ? _enToBn : _bnToEn;
  return value.replaceAllMapped(RegExp(r'[0-9০-৯]'), (m) => map[m[0]!] ?? m[0]!);
}

const _termPairs = [
  ['টি', 'tab'],
  ['পাফ', 'puff'],
  ['±২ unit', '±2 unit'],
  ['চা চামচ', 'TSF'],
  ['মি.লি.', 'ml'],
  ['ফোঁটা', 'drops'],
  ['বার লাগাবেন', 'apply topically'],
  ['বার', 'times/day'],
  ['ঘণ্টা পর পর', 'hourly'],
  ['দিন', 'days'],
  ['সপ্তাহ', 'weeks'],
  ['মাস', 'months'],
  ['বছর', 'years'],
  ['চলবে', 'Continue'],
  ['খাওয়ার আগে', 'Before meal'],
  ['খাওয়ার পরে', 'After meal'],
  ['রাতে ঘুমানোর আগে', 'At bedtime'],
  ['দিনে ২ বার আক্রান্ত স্থানে ব্যবহার করবেন', 'Apply twice daily on affected area'],
  ['রাতে ঘুমানোর আগে লাগাবেন', 'Apply at bedtime'],
];

String convertTerm(String value, {required bool toBangla}) {
  for (final pair in _termPairs) {
    if (!toBangla && pair[0] == value) return pair[1];
    if (toBangla && pair[1] == value) return pair[0];
  }
  return value;
}

PrescribedMedicine convertMedicineLanguage(PrescribedMedicine m, {required bool toBangla}) => m.copyWith(
      morning: convertDigits(m.morning, toBangla: toBangla),
      noon: convertDigits(m.noon, toBangla: toBangla),
      night: convertDigits(m.night, toBangla: toBangla),
      unit: convertTerm(m.unit, toBangla: toBangla),
      quantity: convertDigits(m.quantity, toBangla: toBangla),
      quantityUnit: convertTerm(m.quantityUnit, toBangla: toBangla),
      frequency: convertDigits(m.frequency, toBangla: toBangla),
      frequencyUnit: convertTerm(m.frequencyUnit, toBangla: toBangla),
      durationValue: convertDigits(m.durationValue, toBangla: toBangla),
      durationUnit: convertTerm(m.durationUnit, toBangla: toBangla),
      timing: convertTerm(m.timing, toBangla: toBangla),
    );
