import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/doctor_portal.dart';
import '../rx_catalog.dart';
import 'rx_clinical_pickers.dart';

// ============================================================================
// 6. Smart Medicine Rx Picker (Bangla/English toggle, Brand/Generic, Form-aware)
// ============================================================================

class MedicineRxPickerSheet extends StatefulWidget {
  final List<PrescribedMedicine> medicines;
  final ValueChanged<List<PrescribedMedicine>> onChanged;

  const MedicineRxPickerSheet({super.key, required this.medicines, required this.onChanged});

  @override
  State<MedicineRxPickerSheet> createState() => _MedicineRxPickerSheetState();
}

class _MedicineRxPickerSheetState extends State<MedicineRxPickerSheet> {
  late List<PrescribedMedicine> _medicines;
  final _searchCtrl = TextEditingController();
  int _tab = 0; // 0: Brand, 1: Brand Groups
  String _searchBy = 'brand'; // 'brand' | 'generic'
  bool _isBangla = true;
  String _customForm = 'Tablet';

  @override
  void initState() {
    super.initState();
    _medicines = List.of(widget.medicines);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _update(List<PrescribedMedicine> next) {
    setState(() => _medicines = next);
    widget.onChanged(next);
  }

  void _switchLanguage(bool toBangla) {
    setState(() => _isBangla = toBangla);
    if (_medicines.isNotEmpty) {
      _update(_medicines.map((m) => convertMedicineLanguage(m, toBangla: toBangla)).toList());
    }
  }

  void _toggleCatalogEntry(MedicineCatalogEntry entry) {
    final full = entry.fullBrand.toLowerCase();
    final idx = _medicines.indexWhere((m) => m.brand.toLowerCase() == full);
    if (idx >= 0) {
      _update([..._medicines]..removeAt(idx));
    } else {
      var med = createMedicineFromCatalog(entry);
      if (!_isBangla) med = convertMedicineLanguage(med, toBangla: false);
      _update([..._medicines, med]);
    }
  }

  void _addCustomMedicine() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    const prefixMap = {
      'Tablet': 'Tab.',
      'Capsule': 'Cap.',
      'SC Injection': 'Inj.',
      'Syrup': 'Syrp.',
      'Cream': '',
      'Inhaler': 'Inh.',
      'Drops': 'Drop',
    };
    var med = createMedicineFromCatalog(MedicineCatalogEntry(
      id: 'custom',
      brand: clean,
      strength: '',
      form: _customForm,
      generic: '',
      prefix: prefixMap[_customForm] ?? 'Tab.',
    ));
    if (!_isBangla) med = convertMedicineLanguage(med, toBangla: false);
    _update([..._medicines, med]);
    _searchCtrl.clear();
    setState(() {});
  }

  void _addGroup(List<String> ids) {
    final next = [..._medicines];
    for (final id in ids) {
      final entry = findCatalogById(id);
      if (entry == null) continue;
      final full = entry.fullBrand.toLowerCase();
      if (!next.any((m) => m.brand.toLowerCase() == full)) {
        var med = createMedicineFromCatalog(entry);
        if (!_isBangla) med = convertMedicineLanguage(med, toBangla: false);
        next.add(med);
      }
    }
    _update(next);
  }

  void _updateMed(String id, PrescribedMedicine updated) {
    _update(_medicines.map((m) => m.id == id ? updated : m).toList());
  }

  void _duplicateMed(PrescribedMedicine med) {
    _update([..._medicines, med.copyWith(id: nextRxId('med-copy'))]);
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filteredCatalog = q.isEmpty
        ? kMedicineCatalog
        : kMedicineCatalog.where((m) {
            if (_searchBy == 'brand') {
              return '${m.brand} ${m.strength} ${m.form}'.toLowerCase().contains(q);
            }
            return m.generic.toLowerCase().contains(q) || m.brand.toLowerCase().contains(q);
          }).toList();
    final selectedBrands = _medicines.map((m) => m.brand.toLowerCase()).toSet();

    return PickerSheetShell(
      title: 'Rx, Medicines',
      searchPlaceholder: 'Search medicine or type custom...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustomMedicine,
      headerExtra: ToggleButtons(
        isSelected: [_isBangla, !_isBangla],
        onPressed: (i) => _switchLanguage(i == 0),
        constraints: const BoxConstraints(minHeight: 30, minWidth: 46),
        borderRadius: BorderRadius.circular(8),
        selectedColor: Colors.white,
        fillColor: kRxBlue,
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        children: const [Text('বাংলা'), Text('EN')],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Brand', style: TextStyle(fontSize: 12)),
                  selected: _tab == 0,
                  selectedColor: kRxBlueSoft,
                  onSelected: (_) => setState(() => _tab = 0),
                ),
                ChoiceChip(
                  label: const Text('Brand Groups', style: TextStyle(fontSize: 12)),
                  selected: _tab == 1,
                  selectedColor: kRxBlueSoft,
                  onSelected: (_) => setState(() => _tab = 1),
                ),
                DropdownButton<String>(
                  value: _searchBy,
                  isDense: true,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'brand', child: Text('By Brand', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'generic', child: Text('By Generic', style: TextStyle(fontSize: 12))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _searchBy = v);
                  },
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Custom: ', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    DropdownButton<String>(
                      value: _customForm,
                      isDense: true,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final f in kMedicineForms)
                          DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontSize: 11))),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _customForm = v);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            color: const Color(0xFFEFEFEF),
            padding: const EdgeInsets.all(12),
            child: _tab == 0
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in filteredCatalog)
                        _MedCatalogChip(
                          entry: entry,
                          active: selectedBrands.contains(entry.fullBrand.toLowerCase()),
                          onTap: () => _toggleCatalogEntry(entry),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final grp in kMedicineBrandGroups)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: InkWell(
                            onTap: () => _addGroup(grp.items),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(grp.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF145C84))),
                                  const SizedBox(height: 4),
                                  Text(
                                    grp.items.map((id) => findCatalogById(id)?.brand ?? id).join(', '),
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _medicines.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Tap any medicine above or type a medicine name to configure dosage.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < _medicines.length; i++)
                        _MedicineConfigCard(
                          key: ValueKey(_medicines[i].id),
                          index: i + 1,
                          med: _medicines[i],
                          isBangla: _isBangla,
                          onChanged: (updated) => _updateMed(_medicines[i].id, updated),
                          onDuplicate: () => _duplicateMed(_medicines[i]),
                          onRemove: () => _update(_medicines.where((m) => m.id != _medicines[i].id).toList()),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _MedCatalogChip extends StatelessWidget {
  final MedicineCatalogEntry entry;
  final bool active;
  final VoidCallback onTap;

  const _MedCatalogChip({required this.entry, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: active ? Colors.green.shade400 : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active) ...[
              Icon(Icons.check, size: 14, color: Colors.green.shade700),
              const SizedBox(width: 4),
            ],
            Text(
              '${entry.fullBrand} (${entry.form})',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: active ? Colors.green.shade800 : const Color(0xFF145C84),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicineConfigCard extends StatelessWidget {
  final int index;
  final PrescribedMedicine med;
  final bool isBangla;
  final ValueChanged<PrescribedMedicine> onChanged;
  final VoidCallback onDuplicate;
  final VoidCallback onRemove;

  const _MedicineConfigCard({
    super.key,
    required this.index,
    required this.med,
    required this.isBangla,
    required this.onChanged,
    required this.onDuplicate,
    required this.onRemove,
  });

  List<String> _ensureContains(List<String> items, String value) =>
      items.contains(value) ? items : [value, ...items];

  @override
  Widget build(BuildContext context) {
    final nums = isBangla ? kBanglaNums : kEnglishNums;
    final durNums = isBangla
        ? ['১', '২', '৩', '৫', '৭', '১০', '১৪', '১৫', '২১', '৩০']
        : ['1', '2', '3', '5', '7', '10', '14', '15', '21', '30'];
    final allDurUnits = [...kDurationUnitsBn, ...kDurationUnitsEn];
    final qtyNums = isBangla ? ['0', '½', '১', '১½', '২', '৩', '৪', '৫'] : ['0', '½', '1', '1.5', '2', '3', '4', '5'];
    final qtyUnits = med.form == 'Cream'
        ? ['বার লাগাবেন', 'আক্রান্ত স্থানে লাগাবেন', 'apply topically', 'thin layer']
        : ['চা চামচ', 'মি.লি.', 'ফোঁটা', 'TSF', 'ml', 'drops'];
    final freqNums = isBangla ? ['0', '১', '২', '৩', '৪', '৬', '৮', '১২'] : ['0', '1', '2', '3', '4', '6', '8', '12'];
    final allFreqUnits = [...kScheduleUnitsBn, ...kScheduleUnitsEn];
    final unitOptions = med.form == 'SC Injection'
        ? ['±২ unit', '±2 unit', 'unit', 'ml', 'ampoule', 'vial']
        : med.form == 'Inhaler'
            ? ['পাফ', 'puff', 'ক্যাপসুল']
            : ['টি', 'tab', 'cap', 'পাতা', 'ক্যাপসুল'];
    final timingPresets = med.form == 'Cream'
        ? (isBangla
            ? ['দিনে ২ বার আক্রান্ত স্থানে ব্যবহার করবেন', 'রাতে ঘুমানোর আগে লাগাবেন']
            : ['Apply twice daily on affected area', 'Apply at bedtime'])
        : (isBangla
            ? ['খাওয়ার আগে', 'খাওয়ার পরে', 'রাতে ঘুমানোর আগে']
            : ['Before meal', 'After meal', 'At bedtime']);

    final title = [med.prefix, med.brand].where((s) => s.trim().isNotEmpty).join(' ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: const Color(0xFFF4F5F7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Text('$index. $title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      if (med.generic.isNotEmpty)
                        Text('(${med.generic})', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey.shade600)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(med.form, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: kRxBlue)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20, color: kRxBlue),
                  tooltip: 'Duplicate dose schedule',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDuplicate,
                ),
                IconButton(
                  icon: const Icon(Icons.cancel_outlined, size: 20, color: Colors.red),
                  tooltip: 'Remove',
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextFormField(
              initialValue: med.alternativeBrand,
              onChanged: (v) => onChanged(med.copyWith(alternativeBrand: v)),
              decoration: const InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                prefixText: 'Or: ',
                hintText: 'Add alternative brand',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (med.form == 'Syrup' || med.form == 'Cream') ...[
                    const Text('Quantity & Schedule', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _SmallDropdown(
                          value: med.quantity,
                          items: _ensureContains(qtyNums, med.quantity),
                          onChanged: (v) => onChanged(med.copyWith(quantity: v)),
                        ),
                        _SmallDropdown(
                          value: med.quantityUnit,
                          items: _ensureContains(qtyUnits, med.quantityUnit),
                          onChanged: (v) => onChanged(med.copyWith(quantityUnit: v)),
                        ),
                        const Text('×', style: TextStyle(fontWeight: FontWeight.bold)),
                        _SmallDropdown(
                          value: med.frequency,
                          items: _ensureContains(freqNums, med.frequency),
                          onChanged: (v) => onChanged(med.copyWith(frequency: v)),
                        ),
                        _SmallDropdown(
                          value: med.frequencyUnit,
                          items: _ensureContains(allFreqUnits, med.frequencyUnit),
                          onChanged: (v) => onChanged(med.copyWith(frequencyUnit: v)),
                        ),
                      ],
                    ),
                  ] else ...[
                    const Text('Schedule (Morning + Noon + Night)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _SmallDropdown(
                          value: med.morning,
                          items: _ensureContains(nums, med.morning),
                          onChanged: (v) => onChanged(med.copyWith(morning: v)),
                        ),
                        const Text('+', style: TextStyle(fontWeight: FontWeight.bold)),
                        _SmallDropdown(
                          value: med.noon,
                          items: _ensureContains(nums, med.noon),
                          onChanged: (v) => onChanged(med.copyWith(noon: v)),
                        ),
                        const Text('+', style: TextStyle(fontWeight: FontWeight.bold)),
                        _SmallDropdown(
                          value: med.night,
                          items: _ensureContains(nums, med.night),
                          onChanged: (v) => onChanged(med.copyWith(night: v)),
                        ),
                        const SizedBox(width: 6),
                        _SmallDropdown(
                          value: med.unit,
                          items: _ensureContains(unitOptions, med.unit),
                          onChanged: (v) => onChanged(med.copyWith(unit: v)),
                        ),
                      ],
                    ),
                    if (med.form == 'SC Injection') ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text('Route: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                          const SizedBox(width: 4),
                          Wrap(
                            spacing: 4,
                            children: [
                              for (final r in kInjectionRoutes)
                                ChoiceChip(
                                  label: Text(r, style: const TextStyle(fontSize: 11)),
                                  selected: med.route == r,
                                  selectedColor: kRxBlue,
                                  labelStyle: TextStyle(color: med.route == r ? Colors.white : Colors.black87),
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) => onChanged(med.copyWith(route: r)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                  const Divider(height: 16),
                  Row(
                    children: [
                      const Text('Duration: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                      const SizedBox(width: 6),
                      if (med.durationUnit != 'চলবে' && med.durationUnit != 'Continue') ...[
                        _SmallDropdown(
                          value: med.durationValue,
                          items: _ensureContains(durNums, med.durationValue),
                          onChanged: (v) => onChanged(med.copyWith(durationValue: v)),
                        ),
                        const SizedBox(width: 6),
                      ],
                      _SmallDropdown(
                        value: med.durationUnit,
                        items: _ensureContains(allDurUnits, med.durationUnit),
                        onChanged: (v) => onChanged(med.copyWith(durationUnit: v)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final t in timingPresets)
                  ChoiceChip(
                    label: Text(t, style: const TextStyle(fontSize: 11)),
                    selected: med.timing == t,
                    selectedColor: kRxBlue,
                    labelStyle: TextStyle(color: med.timing == t ? Colors.white : Colors.black87),
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => onChanged(med.copyWith(timing: med.timing == t ? '' : t)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: med.remarks,
              onChanged: (v) => onChanged(med.copyWith(remarks: v)),
              decoration: const InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                hintText: 'Add remarks / special instructions',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _SmallDropdown({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
          items: [for (final item in items) DropdownMenuItem(value: item, child: Text(item))],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

// ============================================================================
// 7. Advices Picker (Bangla + English + Groups)
// ============================================================================

class AdvicesPickerSheet extends StatefulWidget {
  final List<AdviceItem> items;
  final ValueChanged<List<AdviceItem>> onChanged;

  const AdvicesPickerSheet({super.key, required this.items, required this.onChanged});

  @override
  State<AdvicesPickerSheet> createState() => _AdvicesPickerSheetState();
}

class _AdvicesPickerSheetState extends State<AdvicesPickerSheet> {
  late List<AdviceItem> _items;
  final _searchCtrl = TextEditingController();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.items);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _update(List<AdviceItem> next) {
    setState(() => _items = next);
    widget.onChanged(next);
  }

  void _toggle(String text) {
    final idx = _items.indexWhere((i) => i.text.toLowerCase() == text.toLowerCase());
    if (idx >= 0) {
      _update([..._items]..removeAt(idx));
    } else {
      _update([..._items, AdviceItem(id: nextRxId('adv'), text: text)]);
    }
  }

  void _addCustom() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    if (!_items.any((i) => i.text.toLowerCase() == clean.toLowerCase())) {
      _update([..._items, AdviceItem(id: nextRxId('adv'), text: clean)]);
    }
    _searchCtrl.clear();
    setState(() {});
  }

  void _addGroup(List<String> texts) {
    final next = [..._items];
    for (final t in texts) {
      if (!next.any((i) => i.text.toLowerCase() == t.toLowerCase())) {
        next.add(AdviceItem(id: nextRxId('adv'), text: t));
      }
    }
    _update(next);
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty ? kAdviceOptions : kAdviceOptions.where((a) => a.toLowerCase().contains(q)).toList();
    final selectedTexts = _items.map((e) => e.text.toLowerCase()).toSet();

    return PickerSheetShell(
      title: 'Advices',
      searchPlaceholder: 'Search Advices or add custom (Bangla/EN)...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustom,
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Advices', style: TextStyle(fontSize: 12)),
                  selected: _tab == 0,
                  selectedColor: kRxBlueSoft,
                  onSelected: (_) => setState(() => _tab = 0),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Advice Groups', style: TextStyle(fontSize: 12)),
                  selected: _tab == 1,
                  selectedColor: kRxBlueSoft,
                  onSelected: (_) => setState(() => _tab = 1),
                ),
              ],
            ),
          ),
          Container(
            color: const Color(0xFFEFEFEF),
            padding: const EdgeInsets.all(12),
            child: _tab == 0
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final text in filtered)
                        InkWell(
                          onTap: () => _toggle(text),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: selectedTexts.contains(text.toLowerCase())
                                    ? Colors.green.shade400
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (selectedTexts.contains(text.toLowerCase())) ...[
                                  Icon(Icons.check, size: 14, color: Colors.green.shade700),
                                  const SizedBox(width: 4),
                                ],
                                Flexible(
                                  child: Text(
                                    text,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: selectedTexts.contains(text.toLowerCase())
                                          ? Colors.green.shade800
                                          : const Color(0xFF145C84),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final grp in kAdviceGroups)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: InkWell(
                            onTap: () => _addGroup(grp.items),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(grp.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF145C84))),
                                  const SizedBox(height: 4),
                                  Text(grp.items.join(' · '), style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text('Select advice above or type custom advice.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < _items.length; i++)
                        Card(
                          key: ValueKey(_items[i].id),
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 0,
                          color: Colors.grey.shade50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('${i + 1}. ${_items[i].text}', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _update(_items.where((x) => x.id != _items[i].id).toList()),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  initialValue: _items[i].note,
                                  onChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(note: v) : x).toList()),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    hintText: 'Add Note',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8. Follow-up Picker with Quick Chips, Relative Duration & Calendar
// ============================================================================

class FollowUpPickerSheet extends StatefulWidget {
  final FollowUpState followUp;
  final ValueChanged<FollowUpState> onChanged;

  const FollowUpPickerSheet({super.key, required this.followUp, required this.onChanged});

  @override
  State<FollowUpPickerSheet> createState() => _FollowUpPickerSheetState();
}

class _FollowUpPickerSheetState extends State<FollowUpPickerSheet> {
  late FollowUpState _followUp;
  final _searchCtrl = TextEditingController();
  late final TextEditingController _relCtrl;

  @override
  void initState() {
    super.initState();
    _followUp = widget.followUp;
    _relCtrl = TextEditingController(text: _followUp.relativeValue);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _relCtrl.dispose();
    super.dispose();
  }

  void _update(FollowUpState next) {
    setState(() => _followUp = next);
    widget.onChanged(next);
  }

  String _toIso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  void _applyRelativeDays(int days, String val, String unit) {
    final target = DateTime.now().add(Duration(days: days));
    _relCtrl.text = val;
    _update(_followUp.copyWith(date: _toIso(target), relativeValue: val, relativeUnit: unit));
  }

  void _onRelativeChanged(String val, String unit) {
    final numVal = int.tryParse(val);
    var nextDate = _followUp.date;
    if (numVal != null && numVal > 0) {
      final now = DateTime.now();
      DateTime target;
      if (unit == 'দিন' || unit == 'days') {
        target = now.add(Duration(days: numVal));
      } else if (unit == 'সপ্তাহ' || unit == 'weeks') {
        target = now.add(Duration(days: numVal * 7));
      } else {
        target = DateTime(now.year, now.month + numVal, now.day);
      }
      nextDate = _toIso(target);
    }
    _update(_followUp.copyWith(relativeValue: val, relativeUnit: unit, date: nextDate));
  }

  void _togglePhrase(String phrase) {
    final next = _followUp.notes.contains(phrase)
        ? _followUp.notes.where((p) => p != phrase).toList()
        : [..._followUp.notes, phrase];
    _update(_followUp.copyWith(notes: next));
  }

  void _addCustom() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    if (!_followUp.notes.contains(clean)) {
      _update(_followUp.copyWith(notes: [..._followUp.notes, clean]));
    }
    _searchCtrl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filteredPhrases =
        q.isEmpty ? kFollowUpPhrases : kFollowUpPhrases.where((p) => p.toLowerCase().contains(q)).toList();

    final parsedDate = _followUp.date.isNotEmpty ? DateTime.tryParse(_followUp.date) : null;
    final today = DateTime.now();
    final initialCalDate = parsedDate ?? today;

    const quickChips = [
      ('৭ দিন / 7d', 7, '7', 'দিন'),
      ('১০ দিন / 10d', 10, '10', 'দিন'),
      ('১৫ দিন / 15d', 15, '15', 'দিন'),
      ('১ মাস / 1m', 30, '1', 'মাস'),
      ('২ মাস / 2m', 60, '2', 'মাস'),
    ];

    return PickerSheetShell(
      title: 'Follow-up',
      searchPlaceholder: 'Search or add follow-up instruction...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustom,
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Row(
            children: [
              SizedBox(
                width: 68,
                child: TextField(
                  controller: _relCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onChanged: (v) => _onRelativeChanged(v, _followUp.relativeUnit),
                  decoration: const InputDecoration(isDense: true, hintText: '0', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: kFollowUpUnits.contains(_followUp.relativeUnit) ? _followUp.relativeUnit : 'দিন',
                items: [for (final u in kFollowUpUnits) DropdownMenuItem(value: u, child: Text(u))],
                onChanged: (v) {
                  if (v != null) _onRelativeChanged(_followUp.relativeValue, v);
                },
              ),
              const SizedBox(width: 8),
              const Text('পর / after', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
              const Spacer(),
              if (_followUp.date.isNotEmpty)
                TextButton(
                  onPressed: () {
                    _relCtrl.clear();
                    _update(_followUp.copyWith(date: '', relativeValue: ''));
                  },
                  child: const Text('Clear date'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final chip in quickChips)
                ActionChip(
                  label: Text(chip.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  onPressed: () => _applyRelativeDays(chip.$2, chip.$3, chip.$4),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                if (_followUp.date.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: const BoxDecoration(
                      color: kRxBlueSoft,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Text(
                      'Selected Follow-up Date: ${DateFormat('dd/MM/yyyy').format(parsedDate ?? today)}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kRxBlueDark),
                    ),
                  ),
                CalendarDatePicker(
                  key: ValueKey(_followUp.date),
                  initialDate: initialCalDate,
                  firstDate: DateTime(today.year - 1),
                  lastDate: DateTime(today.year + 5),
                  onDateChanged: (d) => _update(_followUp.copyWith(date: _toIso(d))),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: () => _update(_followUp.copyWith(date: _toIso(today))),
                        child: const Text('Today'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: kRxBlueSoft,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
                  ),
                  child: const Text('Follow-Up Phrases', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kRxBlueDark)),
                ),
                Container(
                  color: const Color(0xFFEFEFEF),
                  padding: const EdgeInsets.all(10),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final phrase in filteredPhrases)
                        InkWell(
                          onTap: () => _togglePhrase(phrase),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _followUp.notes.contains(phrase) ? Colors.green.shade400 : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_followUp.notes.contains(phrase)) ...[
                                  Icon(Icons.check, size: 14, color: Colors.green.shade700),
                                  const SizedBox(width: 4),
                                ],
                                Flexible(
                                  child: Text(
                                    phrase,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _followUp.notes.contains(phrase)
                                          ? Colors.green.shade800
                                          : const Color(0xFF145C84),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_followUp.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final n in _followUp.notes)
                  Chip(
                    label: Text(n, style: const TextStyle(fontSize: 12)),
                    onDeleted: () => _togglePhrase(n),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
