import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../models/patient.dart';
import '../../../models/public_booking.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../booking_schedule_utils.dart';
import '../public_booking_repository.dart';
import '../widgets/booking_calendar_picker.dart';
import '../widgets/patient_info_fields.dart';

enum _Category { pathology, radiology }

/// Mirrors the website's /home-sample-collection flow: pick Pathology or
/// Radiology, choose test(s), then schedule a date/time and submit patient
/// details for home sample collection.
class BookTestScreen extends ConsumerStatefulWidget {
  const BookTestScreen({super.key});

  @override
  ConsumerState<BookTestScreen> createState() => _BookTestScreenState();
}

class _BookTestScreenState extends ConsumerState<BookTestScreen> {
  _Category? _category;
  List<LabTestItem> _tests = [];
  bool _isLoadingTests = true;
  String? _loadError;

  final _searchController = TextEditingController();
  String _search = '';
  String _sampleFilter = 'all';
  final Set<int> _selectedTestIds = {};

  _ScheduleTarget? _scheduling;

  @override
  void initState() {
    super.initState();
    _loadTests();
    _searchController.addListener(() => setState(() => _search = _searchController.text.trim().toLowerCase()));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTests() async {
    try {
      final tests = await ref.read(publicBookingRepositoryProvider).labTests();
      setState(() => _tests = tests);
    } on ApiException catch (e) {
      setState(() => _loadError = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoadingTests = false);
    }
  }

  List<String> get _sampleTypes {
    final set = <String>{};
    for (final t in _tests) {
      if ((t.sampleType ?? '').trim().isNotEmpty) set.add(t.sampleType!.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  List<LabTestItem> get _filteredTests {
    return _tests.where((t) {
      if (_sampleFilter != 'all' && (t.sampleType ?? '').trim() != _sampleFilter) return false;
      if (_search.isEmpty) return true;
      return t.name.toLowerCase().contains(_search) ||
          (t.category ?? '').toLowerCase().contains(_search) ||
          (t.sampleType ?? '').toLowerCase().contains(_search) ||
          (t.code ?? '').toLowerCase().contains(_search);
    }).toList();
  }

  List<LabTestItem> get _selectedTests => _tests.where((t) => _selectedTestIds.contains(t.id)).toList();

  double get _selectedTotal =>
      _selectedTests.isEmpty ? 0 : _selectedTests.fold(0.0, (s, t) => s + t.price) + kHomeCollectionFee;

  void _openPathologySchedule(List<LabTestItem> items) {
    if (items.isEmpty) return;
    final total = items.fold(0.0, (s, t) => s + t.price) + kHomeCollectionFee;
    final names = items.map((t) => '${t.name} (Tk ${t.price.toStringAsFixed(0)})').join(', ');
    setState(() {
      _scheduling = _ScheduleTarget(
        title: items.length == 1 ? items.first.name : '${items.length} Pathology Tests',
        serviceType: 'pathology',
        totalFee: total,
        timeSlots: kHomeVisitTimes,
        notesPrefix: 'Home Sample Collection — Pathology: $names',
      );
    });
  }

  void _openRadiologySchedule(RadiologyItem item) {
    setState(() {
      _scheduling = _ScheduleTarget(
        title: item.label,
        serviceType: 'radiology',
        totalFee: item.price,
        timeSlots: item.timeSlots ?? kHomeVisitTimes,
        notesPrefix: 'Home Sample Collection — Radiology: ${item.label}',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Test')),
      body: _isLoadingTests
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_loadError != null) ErrorBanner(_loadError!),
                const Text(
                  'Choose Pathology or Radiology, select your test, pick a convenient date and time — our certified team will visit your doorstep.',
                  style: TextStyle(color: Colors.grey, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _CategoryCard(
                        icon: Icons.science_outlined,
                        label: '1. Pathology',
                        subtitle: '${_tests.length} tests available',
                        selected: _category == _Category.pathology,
                        onTap: () => setState(() => _category = _Category.pathology),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CategoryCard(
                        icon: Icons.biotech_outlined,
                        label: '2. Radiology',
                        subtitle: 'X-Ray · ECG · Sleep study',
                        selected: _category == _Category.radiology,
                        onTap: () => setState(() => _category = _Category.radiology),
                      ),
                    ),
                  ],
                ),
                if (_category == _Category.pathology) ..._buildPathologySection(),
                if (_category == _Category.radiology) ..._buildRadiologySection(),
              ],
            ),
      bottomSheet: _scheduling == null
          ? null
          : _ScheduleSheet(
              target: _scheduling!,
              onClose: () => setState(() => _scheduling = null),
            ),
    );
  }

  List<Widget> _buildPathologySection() {
    final filtered = _filteredTests;
    return [
      const Divider(height: 32),
      const Text('Pathology — All tests', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      const SizedBox(height: 10),
      TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Search by name, category, or sample...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
      if (_sampleTypes.length > 1) ...[
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _sampleFilter,
          decoration: const InputDecoration(labelText: 'Sample type', border: OutlineInputBorder()),
          items: [
            const DropdownMenuItem(value: 'all', child: Text('All sample types')),
            ..._sampleTypes.map((s) => DropdownMenuItem(value: s, child: Text(s))),
          ],
          onChanged: (v) => setState(() => _sampleFilter = v!),
        ),
      ],
      const SizedBox(height: 12),
      if (filtered.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('No tests matched your search.', style: TextStyle(color: Colors.grey))),
        )
      else
        ...filtered.map((test) {
          final checked = _selectedTestIds.contains(test.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: checked ? AppColors.cream : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: checked ? AppColors.brand : Colors.transparent),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => setState(() {
                      if (checked) {
                        _selectedTestIds.remove(test.id);
                      } else {
                        _selectedTestIds.add(test.id);
                      }
                    }),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(checked ? Icons.check_box : Icons.check_box_outline_blank,
                            color: checked ? AppColors.brand : Colors.grey, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(test.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                children: [
                                  if (test.category != null) _tag(test.category!),
                                  if (test.sampleType != null) _tag(test.sampleType!),
                                  if (test.requiresFasting) _tag('Fasting'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tk ${test.price.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brand)),
                      OutlinedButton(
                        onPressed: () => _openPathologySchedule([test]),
                        child: const Text('Book Now'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      if (_selectedTestIds.isNotEmpty)
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 90),
          decoration: BoxDecoration(
            color: AppColors.cream,
            border: Border.all(color: AppColors.brandLight),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_selectedTestIds.length} test(s) selected', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    Text('+ Tk ${kHomeCollectionFee.toStringAsFixed(0)} home collection fee', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    Text('Total: Tk ${_selectedTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brand)),
                  ],
                ),
              ),
              TextButton(onPressed: () => setState(() => _selectedTestIds.clear()), child: const Text('Clear')),
              const SizedBox(width: 4),
              FilledButton(onPressed: () => _openPathologySchedule(_selectedTests), child: const Text('Schedule')),
            ],
          ),
        ),
    ];
  }

  List<Widget> _buildRadiologySection() {
    return [
      const Divider(height: 32),
      const Text('Radiology', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      const SizedBox(height: 10),
      ...kRadiologyItems.map((item) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                backgroundColor: AppColors.brand.withOpacity(0.1),
                child: Text(item.roman, style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.bold)),
              ),
              title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${item.subtitle}\nFee: Tk ${item.price.toStringAsFixed(0)}'),
              isThreeLine: true,
              trailing: FilledButton(onPressed: () => _openRadiologySchedule(item), child: const Text('Book')),
            ),
          )),
      const SizedBox(height: 80),
    ];
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.brandLight)),
        child: Text(text, style: const TextStyle(fontSize: 10.5)),
      );
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryCard({required this.icon, required this.label, required this.subtitle, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.cream : Colors.white,
          border: Border.all(color: selected ? AppColors.brand : AppColors.brandLight),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.brand),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _ScheduleTarget {
  final String title;
  final String serviceType;
  final double totalFee;
  final List<String> timeSlots;
  final String notesPrefix;

  _ScheduleTarget({
    required this.title,
    required this.serviceType,
    required this.totalFee,
    required this.timeSlots,
    required this.notesPrefix,
  });
}

class _ScheduleSheet extends ConsumerStatefulWidget {
  final _ScheduleTarget target;
  final VoidCallback onClose;
  const _ScheduleSheet({required this.target, required this.onClose});

  @override
  ConsumerState<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends ConsumerState<_ScheduleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  String _gender = Patient.genders.first;

  late DateTime _today;
  late String _selectedDate;
  String? _selectedTime;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _today = dateOnly(DateTime.now());
    _selectedDate = _firstAvailableDate();
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _firstAvailableDate() {
    for (var offset = 0; offset < 14; offset++) {
      final d = _today.add(Duration(days: offset));
      if (!isFriday(d)) return toIsoDate(d);
    }
    return toIsoDate(_today);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTime == null) {
      setState(() => _error = 'Pick a time slot.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final receipt = await ref.read(publicBookingRepositoryProvider).createBooking({
        'type': 'home_collection',
        'service_type': widget.target.serviceType,
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
        'gender': _gender,
        'age': int.tryParse(_age.text) ?? 0,
        'patient_address': _address.text.trim(),
        'preferred_date': _selectedDate,
        'preferred_time': _selectedTime,
        'subtotal': widget.target.totalFee,
        'notes': [widget.target.notesPrefix, if (_notes.text.trim().isNotEmpty) _notes.text.trim()].join('. '),
      });
      if (mounted) context.pushReplacement('/booking-confirmation', extra: receipt);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [BoxShadow(blurRadius: 14, color: Colors.black26)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            decoration: const BoxDecoration(
              color: AppColors.brand,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.target.title} · Tk ${widget.target.totalFee.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                ),
                IconButton(onPressed: widget.onClose, icon: const Icon(Icons.close, color: Colors.white)),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ErrorBanner(_error!),
                    BookingCalendarPicker(
                      today: _today,
                      selectedDate: _selectedDate,
                      isDateAvailable: (d) => !isFriday(d),
                      onDateSelected: (iso) => setState(() {
                        _selectedDate = iso;
                        _selectedTime = null;
                      }),
                      timeSlots: widget.target.timeSlots,
                      selectedTime: _selectedTime,
                      onTimeSelected: (time) => setState(() => _selectedTime = time),
                      availabilityNote: 'Collection available Saturday – Thursday (Fridays closed).',
                    ),
                    if (_selectedTime != null) ...[
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 10),
                      PatientInfoFields(
                        name: _name,
                        age: _age,
                        phone: _phone,
                        email: _email,
                        address: _address,
                        notes: _notes,
                        gender: _gender,
                        onGenderChanged: (v) => setState(() => _gender = v),
                        addressRequired: true,
                      ),
                      const SizedBox(height: 16),
                      LoadingButton(
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                        label: 'Confirm booking · Tk ${widget.target.totalFee.toStringAsFixed(0)}',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
