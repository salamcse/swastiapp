import 'package:flutter/material.dart';

import '../../../models/doctor_portal.dart';
import '../rx_catalog.dart';

const Color kRxBlue = Color(0xFF1D6FA5);
const Color kRxBlueSoft = Color(0xFFB9D8EC);
const Color kRxBlueDark = Color(0xFF0E4B73);

/// Shared bottom-sheet shell used by all 8 clinical pickers.
class PickerSheetShell extends StatelessWidget {
  final String title;
  final String? searchPlaceholder;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onAddCustom;
  final Widget? headerExtra;
  final Widget body;

  const PickerSheetShell({
    super.key,
    required this.title,
    this.searchPlaceholder,
    this.searchController,
    this.onSearchChanged,
    this.onAddCustom,
    this.headerExtra,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        expand: false,
        builder: (context, _) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                      ),
                      if (headerExtra != null) ...[
                        headerExtra!,
                        const SizedBox(width: 8),
                      ],
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: kRxBlue,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Done', style: TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                if (searchController != null && onSearchChanged != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      onSubmitted: (_) => onAddCustom?.call(),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: searchPlaceholder ?? 'Search...',
                        prefixIcon: const Icon(Icons.search, size: 18, color: kRxBlue),
                        suffixIcon: (searchController!.text.trim().isNotEmpty && onAddCustom != null)
                            ? Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: TextButton(
                                  onPressed: onAddCustom,
                                  child: const Text('+ Add', style: TextStyle(color: kRxBlue, fontWeight: FontWeight.bold)),
                                ),
                              )
                            : null,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                Expanded(child: body),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TabBarRow extends StatelessWidget {
  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  const _TabBarRow({required this.tabs, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < tabs.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: InkWell(
                  onTap: () => onSelect(i),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected == i ? kRxBlueSoft : Colors.transparent,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                    child: Text(
                      tabs[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected == i ? kRxBlueDark : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SelectablePill({required this.label, required this.active, required this.onTap});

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
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: active ? Colors.green.shade800 : const Color(0xFF145C84),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GroupCard({required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF145C84))),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 1. Chief Complaint Picker
// ============================================================================

class ChiefComplaintPickerSheet extends StatefulWidget {
  final List<ComplaintItem> items;
  final ValueChanged<List<ComplaintItem>> onChanged;

  const ChiefComplaintPickerSheet({super.key, required this.items, required this.onChanged});

  @override
  State<ChiefComplaintPickerSheet> createState() => _ChiefComplaintPickerSheetState();
}

class _ChiefComplaintPickerSheetState extends State<ChiefComplaintPickerSheet> {
  late List<ComplaintItem> _items;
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

  void _update(List<ComplaintItem> next) {
    setState(() => _items = next);
    widget.onChanged(next);
  }

  void _toggle(String name) {
    final idx = _items.indexWhere((i) => i.name.toLowerCase() == name.toLowerCase());
    if (idx >= 0) {
      _update([..._items]..removeAt(idx));
    } else {
      _update([..._items, ComplaintItem(id: nextRxId('cc'), name: name)]);
    }
  }

  void _addCustom() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    if (!_items.any((i) => i.name.toLowerCase() == clean.toLowerCase())) {
      _update([..._items, ComplaintItem(id: nextRxId('cc'), name: clean)]);
    }
    _searchCtrl.clear();
    setState(() {});
  }

  void _addGroup(List<String> names) {
    final next = [..._items];
    for (final n in names) {
      if (!next.any((i) => i.name.toLowerCase() == n.toLowerCase())) {
        next.add(ComplaintItem(id: nextRxId('cc'), name: n));
      }
    }
    _update(next);
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty ? kChiefComplaints : kChiefComplaints.where((c) => c.toLowerCase().contains(q)).toList();
    final selectedNames = _items.map((e) => e.name.toLowerCase()).toSet();

    return PickerSheetShell(
      title: 'Chief Complaint',
      searchPlaceholder: 'Search Chief Complaint or add custom...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustom,
      body: ListView(
        children: [
          _TabBarRow(tabs: const ['Chief Complaints', 'Complaint Groups'], selected: _tab, onSelect: (i) => setState(() => _tab = i)),
          Container(
            color: const Color(0xFFEFEFEF),
            padding: const EdgeInsets.all(12),
            child: _tab == 0
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final name in filtered)
                        _SelectablePill(
                          label: name,
                          active: selectedNames.contains(name.toLowerCase()),
                          onTap: () => _toggle(name),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final grp in kChiefComplaintGroups)
                        _GroupCard(title: grp.name, subtitle: grp.items.join(', '), onTap: () => _addGroup(grp.items)),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text('Tap any complaint above or type to add custom.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < _items.length; i++)
                        _DurationNoteRow(
                          key: ValueKey(_items[i].id),
                          index: i + 1,
                          title: _items[i].name,
                          duration: _items[i].duration,
                          unit: _items[i].unit,
                          note: _items[i].note,
                          noteHint: 'Add note (e.g. Khawer por)',
                          onDurationChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(duration: v) : x).toList()),
                          onUnitChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(unit: v) : x).toList()),
                          onNoteChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(note: v) : x).toList()),
                          onRemove: () => _update(_items.where((x) => x.id != _items[i].id).toList()),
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
// 2. History Picker (6 Categories)
// ============================================================================

class HistoryPickerSheet extends StatefulWidget {
  final List<HistoryItem> items;
  final ValueChanged<List<HistoryItem>> onChanged;

  const HistoryPickerSheet({super.key, required this.items, required this.onChanged});

  @override
  State<HistoryPickerSheet> createState() => _HistoryPickerSheetState();
}

class _HistoryPickerSheetState extends State<HistoryPickerSheet> {
  late List<HistoryItem> _items;
  final _searchCtrl = TextEditingController();
  int _catIdx = 0;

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

  String get _activeCat => kHistoryCategories[_catIdx];

  void _update(List<HistoryItem> next) {
    setState(() => _items = next);
    widget.onChanged(next);
  }

  void _toggle(String name) {
    final idx = _items.indexWhere((i) => i.category == _activeCat && i.name.toLowerCase() == name.toLowerCase());
    if (idx >= 0) {
      _update([..._items]..removeAt(idx));
    } else {
      _update([..._items, HistoryItem(id: nextRxId('hist'), category: _activeCat, name: name)]);
    }
  }

  void _addCustom() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    _update([..._items, HistoryItem(id: nextRxId('hist'), category: _activeCat, name: clean)]);
    _searchCtrl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final options = kHistoryOptions[_activeCat] ?? const [];
    final filtered = q.isEmpty ? options : options.where((x) => x.toLowerCase().contains(q)).toList();
    final selectedKeys = _items.map((e) => '${e.category}:${e.name.toLowerCase()}').toSet();

    return PickerSheetShell(
      title: 'History',
      searchPlaceholder: 'Search/Add History...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustom,
      body: ListView(
        children: [
          _TabBarRow(tabs: kHistoryCategories, selected: _catIdx, onSelect: (i) => setState(() => _catIdx = i)),
          Container(
            color: const Color(0xFFEFEFEF),
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in filtered)
                  _SelectablePill(
                    label: name,
                    active: selectedKeys.contains('$_activeCat:${name.toLowerCase()}'),
                    onTap: () => _toggle(name),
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
                      child: Text('Select any history item above or type to add custom.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < _items.length; i++)
                        _DurationNoteRow(
                          key: ValueKey(_items[i].id),
                          index: i + 1,
                          title: _items[i].name,
                          badge: _items[i].category != 'General' ? _items[i].category : null,
                          duration: _items[i].duration,
                          unit: _items[i].unit,
                          note: _items[i].note,
                          noteHint: 'Note (e.g. Rt)',
                          onDurationChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(duration: v) : x).toList()),
                          onUnitChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(unit: v) : x).toList()),
                          onNoteChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(note: v) : x).toList()),
                          onRemove: () => _update(_items.where((x) => x.id != _items[i].id).toList()),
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
// 3. On Examinations (O/E) Picker
// ============================================================================

class OnExaminationsPickerSheet extends StatefulWidget {
  final GeneralExamState exam;
  final ValueChanged<GeneralExamState> onChanged;

  const OnExaminationsPickerSheet({super.key, required this.exam, required this.onChanged});

  @override
  State<OnExaminationsPickerSheet> createState() => _OnExaminationsPickerSheetState();
}

class _OnExaminationsPickerSheetState extends State<OnExaminationsPickerSheet> {
  late GeneralExamState _exam;
  int _tab = 0; // 0: General Exam, 1: Observation, 2: Observation Groups
  final _obsSearchCtrl = TextEditingController();
  late final TextEditingController _sysCtrl;
  late final TextEditingController _diaCtrl;
  late final TextEditingController _pulseCtrl;
  late final TextEditingController _tempCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightFtCtrl;
  late final TextEditingController _heightInCtrl;
  late final TextEditingController _customNoteCtrl;

  @override
  void initState() {
    super.initState();
    _exam = widget.exam;
    _sysCtrl = TextEditingController(text: _exam.systolic);
    _diaCtrl = TextEditingController(text: _exam.diastolic);
    _pulseCtrl = TextEditingController(text: _exam.pulse);
    _tempCtrl = TextEditingController(text: _exam.temperature);
    _weightCtrl = TextEditingController(text: _exam.weight);
    _heightFtCtrl = TextEditingController(text: _exam.heightFeet);
    _heightInCtrl = TextEditingController(text: _exam.heightInch);
    _customNoteCtrl = TextEditingController(text: _exam.customNote);
  }

  @override
  void dispose() {
    _obsSearchCtrl.dispose();
    _sysCtrl.dispose();
    _diaCtrl.dispose();
    _pulseCtrl.dispose();
    _tempCtrl.dispose();
    _weightCtrl.dispose();
    _heightFtCtrl.dispose();
    _heightInCtrl.dispose();
    _customNoteCtrl.dispose();
    super.dispose();
  }

  void _update(GeneralExamState next) {
    setState(() => _exam = next);
    widget.onChanged(next);
  }

  void _toggleObs(String label) {
    final next = _exam.observations.contains(label)
        ? _exam.observations.where((x) => x != label).toList()
        : [..._exam.observations, label];
    _update(_exam.copyWith(observations: next));
  }

  void _addObsGroup(List<String> items) {
    final merged = {..._exam.observations, ...items}.toList();
    _update(_exam.copyWith(observations: merged));
  }

  @override
  Widget build(BuildContext context) {
    final obsQuery = _obsSearchCtrl.text.trim().toLowerCase();
    final filteredObs = obsQuery.isEmpty
        ? kObservationOptions
        : kObservationOptions.where((o) => o.toLowerCase().contains(obsQuery)).toList();

    return PickerSheetShell(
      title: 'On Examinations (O/E)',
      body: ListView(
        children: [
          _TabBarRow(
            tabs: const ['General Examination', 'Observation', 'Observation Groups'],
            selected: _tab,
            onSelect: (i) => setState(() => _tab = i),
          ),
          if (_tab == 0)
            Container(
              color: const Color(0xFFF3F4F6),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Blood Pressure (mm Hg)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _sysCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => _update(_exam.copyWith(systolic: v)),
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            hintText: 'Systolic',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('/', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _diaCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => _update(_exam.copyWith(diastolic: v)),
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            hintText: 'Diastolic',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Pulse (BPM)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: TextField(
                          controller: _pulseCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => _update(_exam.copyWith(pulse: v)),
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            hintText: 'BPM',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final r in kPulseRhythms)
                              ChoiceChip(
                                label: Text(r, style: const TextStyle(fontSize: 11)),
                                selected: _exam.pulseRhythm == r,
                                selectedColor: kRxBlue,
                                labelStyle: TextStyle(color: _exam.pulseRhythm == r ? Colors.white : Colors.black87),
                                onSelected: (_) => _update(_exam.copyWith(pulseRhythm: _exam.pulseRhythm == r ? '' : r)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Temperature', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tempCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => _update(_exam.copyWith(temperature: v)),
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            hintText: 'Temperature',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _exam.tempUnit,
                        items: const [
                          DropdownMenuItem(value: '°F', child: Text('°F')),
                          DropdownMenuItem(value: '°C', child: Text('°C')),
                        ],
                        onChanged: (v) {
                          if (v != null) _update(_exam.copyWith(tempUnit: v));
                        },
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          final norm = _exam.tempUnit == '°F' ? '98.6' : '37.0';
                          _tempCtrl.text = norm;
                          _update(_exam.copyWith(temperature: norm));
                        },
                        child: const Text('Normal'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Weight', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _weightCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                onChanged: (v) => _update(_exam.copyWith(weight: v)),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  hintText: 'Weight',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<String>(
                              value: _exam.weightUnit,
                              items: const [
                                DropdownMenuItem(value: 'kg', child: Text('kg')),
                                DropdownMenuItem(value: 'lb', child: Text('lb')),
                              ],
                              onChanged: (v) {
                                if (v != null) _update(_exam.copyWith(weightUnit: v));
                              },
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: _exam.showWeight,
                          title: const Text('Show weight in prescription', style: TextStyle(fontSize: 12)),
                          onChanged: (v) => _update(_exam.copyWith(showWeight: v ?? true)),
                        ),
                        const Divider(),
                        const Text('Height', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _heightFtCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                onChanged: (v) => _update(_exam.copyWith(heightFeet: v)),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: _exam.heightUnit == 'ft' ? 'Feet' : 'cm',
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                            ),
                            if (_exam.heightUnit == 'ft') ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _heightInCtrl,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  onChanged: (v) => _update(_exam.copyWith(heightInch: v)),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    hintText: 'Inch',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(width: 8),
                            DropdownButton<String>(
                              value: _exam.heightUnit,
                              items: const [
                                DropdownMenuItem(value: 'ft', child: Text('ft')),
                                DropdownMenuItem(value: 'cm', child: Text('cm')),
                              ],
                              onChanged: (v) {
                                if (v != null) _update(_exam.copyWith(heightUnit: v));
                              },
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: _exam.showHeight,
                          title: const Text('Show height in prescription', style: TextStyle(fontSize: 12)),
                          onChanged: (v) => _update(_exam.copyWith(showHeight: v ?? true)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (_tab == 1)
            Container(
              color: const Color(0xFFEFEFEF),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _obsSearchCtrl,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (v) {
                      if (v.trim().isNotEmpty) {
                        _toggleObs(v.trim());
                        _obsSearchCtrl.clear();
                      }
                    },
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Search or add custom O/E observation...',
                      suffixIcon: _obsSearchCtrl.text.trim().isNotEmpty
                          ? TextButton(
                              onPressed: () {
                                _toggleObs(_obsSearchCtrl.text.trim());
                                _obsSearchCtrl.clear();
                              },
                              child: const Text('+ Add'),
                            )
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final obs in filteredObs)
                        _SelectablePill(
                          label: obs,
                          active: _exam.observations.contains(obs),
                          onTap: () => _toggleObs(obs),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _customNoteCtrl,
                    maxLines: 3,
                    onChanged: (v) => _update(_exam.copyWith(customNote: v)),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Additional clinical examination notes...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          if (_tab == 2)
            Container(
              color: const Color(0xFFEFEFEF),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final grp in kObservationGroups)
                    _GroupCard(
                      title: grp.name,
                      subtitle: grp.items.join(' · '),
                      onTap: () {
                        _addObsGroup(grp.items);
                        setState(() => _tab = 1);
                      },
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
// 4. Diagnosis Picker
// ============================================================================

class DiagnosisPickerSheet extends StatefulWidget {
  final List<DiagnosisItem> items;
  final ValueChanged<List<DiagnosisItem>> onChanged;

  const DiagnosisPickerSheet({super.key, required this.items, required this.onChanged});

  @override
  State<DiagnosisPickerSheet> createState() => _DiagnosisPickerSheetState();
}

class _DiagnosisPickerSheetState extends State<DiagnosisPickerSheet> {
  late List<DiagnosisItem> _items;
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

  void _update(List<DiagnosisItem> next) {
    setState(() => _items = next);
    widget.onChanged(next);
  }

  void _toggle(String name) {
    final idx = _items.indexWhere((i) => i.name.toLowerCase() == name.toLowerCase());
    if (idx >= 0) {
      _update([..._items]..removeAt(idx));
    } else {
      _update([..._items, DiagnosisItem(id: nextRxId('dx'), name: name)]);
    }
  }

  void _addCustom() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    if (!_items.any((i) => i.name.toLowerCase() == clean.toLowerCase())) {
      _update([..._items, DiagnosisItem(id: nextRxId('dx'), name: clean)]);
    }
    _searchCtrl.clear();
    setState(() {});
  }

  void _addGroup(List<String> names) {
    final next = [..._items];
    for (final n in names) {
      if (!next.any((i) => i.name.toLowerCase() == n.toLowerCase())) {
        next.add(DiagnosisItem(id: nextRxId('dx'), name: n));
      }
    }
    _update(next);
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty ? kDiagnosisOptions : kDiagnosisOptions.where((d) => d.toLowerCase().contains(q)).toList();
    final selectedNames = _items.map((e) => e.name.toLowerCase()).toSet();

    return PickerSheetShell(
      title: 'Diagnosis',
      searchPlaceholder: 'Search Diagnosis or add custom...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustom,
      body: ListView(
        children: [
          _TabBarRow(tabs: const ['Diagnosis', 'Diagnosis Groups'], selected: _tab, onSelect: (i) => setState(() => _tab = i)),
          Container(
            color: const Color(0xFFEFEFEF),
            padding: const EdgeInsets.all(12),
            child: _tab == 0
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final name in filtered)
                        _SelectablePill(
                          label: name,
                          active: selectedNames.contains(name.toLowerCase()),
                          onTap: () => _toggle(name),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final grp in kDiagnosisGroups)
                        _GroupCard(title: grp.name, subtitle: grp.items.join(', '), onTap: () => _addGroup(grp.items)),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text('Select any diagnosis above or type custom diagnosis.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < _items.length; i++)
                        _DurationNoteRow(
                          key: ValueKey(_items[i].id),
                          index: i + 1,
                          title: _items[i].query ? '? ${_items[i].name}' : _items[i].name,
                          queryValue: _items[i].query,
                          onQueryChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(query: v) : x).toList()),
                          duration: _items[i].duration,
                          unit: _items[i].unit,
                          note: _items[i].note,
                          noteHint: 'Add Note',
                          onDurationChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(duration: v) : x).toList()),
                          onUnitChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(unit: v) : x).toList()),
                          onNoteChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(note: v) : x).toList()),
                          onRemove: () => _update(_items.where((x) => x.id != _items[i].id).toList()),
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
// 5. Investigation Picker
// ============================================================================

class InvestigationPickerSheet extends StatefulWidget {
  final List<InvestigationItem> items;
  final ValueChanged<List<InvestigationItem>> onChanged;
  final VoidCallback onMoveToHistory;

  const InvestigationPickerSheet({
    super.key,
    required this.items,
    required this.onChanged,
    required this.onMoveToHistory,
  });

  @override
  State<InvestigationPickerSheet> createState() => _InvestigationPickerSheetState();
}

class _InvestigationPickerSheetState extends State<InvestigationPickerSheet> {
  late List<InvestigationItem> _items;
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

  void _update(List<InvestigationItem> next) {
    setState(() => _items = next);
    widget.onChanged(next);
  }

  void _toggle(String name) {
    final idx = _items.indexWhere((i) => i.name.toLowerCase() == name.toLowerCase());
    if (idx >= 0) {
      _update([..._items]..removeAt(idx));
    } else {
      _update([..._items, InvestigationItem(id: nextRxId('inv'), name: name)]);
    }
  }

  void _addCustom() {
    final clean = _searchCtrl.text.trim();
    if (clean.isEmpty) return;
    if (!_items.any((i) => i.name.toLowerCase() == clean.toLowerCase())) {
      _update([..._items, InvestigationItem(id: nextRxId('inv'), name: clean)]);
    }
    _searchCtrl.clear();
    setState(() {});
  }

  void _addGroup(List<String> names) {
    final next = [..._items];
    for (final n in names) {
      if (!next.any((i) => i.name.toLowerCase() == n.toLowerCase())) {
        next.add(InvestigationItem(id: nextRxId('inv'), name: n));
      }
    }
    _update(next);
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered =
        q.isEmpty ? kInvestigationOptions : kInvestigationOptions.where((inv) => inv.toLowerCase().contains(q)).toList();
    final selectedNames = _items.map((e) => e.name.toLowerCase()).toSet();

    return PickerSheetShell(
      title: 'Investigation',
      searchPlaceholder: 'Search Investigation or add custom...',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      onAddCustom: _addCustom,
      headerExtra: _items.isNotEmpty
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: kRxBlue,
                side: const BorderSide(color: kRxBlue),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: widget.onMoveToHistory,
              child: const Text('Move to History', style: TextStyle(fontSize: 11)),
            )
          : null,
      body: ListView(
        children: [
          _TabBarRow(tabs: const ['Investigations', 'Investigation Groups'], selected: _tab, onSelect: (i) => setState(() => _tab = i)),
          Container(
            color: const Color(0xFFEFEFEF),
            padding: const EdgeInsets.all(12),
            child: _tab == 0
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final name in filtered)
                        _SelectablePill(
                          label: name,
                          active: selectedNames.contains(name.toLowerCase()),
                          onTap: () => _toggle(name),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final grp in kInvestigationGroups)
                        _GroupCard(title: grp.name, subtitle: grp.items.join(', '), onTap: () => _addGroup(grp.items)),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text('Select investigations above or add a custom test.', style: TextStyle(color: Colors.grey, fontSize: 12)),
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
                                      child: Text('${i + 1}. ${_items[i].name}',
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _update(_items.where((x) => x.id != _items[i].id).toList()),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        initialValue: _items[i].instruction,
                                        onChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(instruction: v) : x).toList()),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          filled: true,
                                          fillColor: Colors.white,
                                          hintText: 'Instruction (e.g. Fasting)',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        initialValue: _items[i].result,
                                        onChanged: (v) => _update(_items.map((x) => x.id == _items[i].id ? x.copyWith(result: v) : x).toList()),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          filled: true,
                                          fillColor: Colors.white,
                                          hintText: 'Add Result',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ],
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
// Shared Duration + Unit + Note Item Row
// ============================================================================

class _DurationNoteRow extends StatelessWidget {
  final int index;
  final String title;
  final String? badge;
  final bool? queryValue;
  final ValueChanged<bool>? onQueryChanged;
  final String duration;
  final String unit;
  final String note;
  final String noteHint;
  final ValueChanged<String> onDurationChanged;
  final ValueChanged<String> onUnitChanged;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onRemove;

  const _DurationNoteRow({
    super.key,
    required this.index,
    required this.title,
    this.badge,
    this.queryValue,
    this.onQueryChanged,
    required this.duration,
    required this.unit,
    required this.note,
    required this.noteHint,
    required this.onDurationChanged,
    required this.onUnitChanged,
    required this.onNoteChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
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
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text('$index. $title', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
                          child: Text(badge!, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                        ),
                    ],
                  ),
                ),
                if (queryValue != null && onQueryChanged != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Checkbox(
                        value: queryValue,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) => onQueryChanged!(v ?? false),
                      ),
                    ],
                  ),
                IconButton(
                  icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('for ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                SizedBox(
                  width: 68,
                  child: TextFormField(
                    initialValue: duration,
                    onChanged: onDurationChanged,
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Dur.',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                DropdownButton<String>(
                  value: kDurationUnits.contains(unit) ? unit : 'days',
                  isDense: true,
                  items: [for (final u in kDurationUnits) DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 12)))],
                  onChanged: (v) {
                    if (v != null) onUnitChanged(v);
                  },
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextFormField(
                    initialValue: note,
                    onChanged: onNoteChanged,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      hintText: noteHint,
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
