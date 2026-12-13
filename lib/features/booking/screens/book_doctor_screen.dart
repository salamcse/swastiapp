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

/// Mirrors the website's /doctors list + doctor-profile booking flow:
/// browse/search/filter doctors, open a profile, pick online/offline mode
/// (if supported), schedule a real available date/time, then submit patient
/// details (with an optional health package add-on for offline visits).
class BookDoctorScreen extends ConsumerStatefulWidget {
  const BookDoctorScreen({super.key});

  @override
  ConsumerState<BookDoctorScreen> createState() => _BookDoctorScreenState();
}

class _BookDoctorScreenState extends ConsumerState<BookDoctorScreen> {
  List<PublicDoctor> _doctors = [];
  bool _isLoading = true;
  String? _error;

  final _searchController = TextEditingController();
  String _search = '';
  int? _specialtyFilter;

  int? _openDoctorId;
  DoctorDetail? _detail;
  bool _isLoadingDetail = false;
  String? _detailError;
  List<HealthPackageOption> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
    _searchController.addListener(() => setState(() => _search = _searchController.text.trim().toLowerCase()));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    try {
      final doctors = await ref.read(publicBookingRepositoryProvider).doctors();
      setState(() => _doctors = doctors);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<_Specialty> get _specialties {
    final map = <int, String>{};
    for (final d in _doctors) {
      if (d.specialtyName != null) map[d.specialtyId] = d.specialtyName!;
    }
    final list = map.entries.map((e) => _Specialty(e.key, e.value)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<PublicDoctor> get _filteredDoctors {
    return _doctors.where((d) {
      if (_specialtyFilter != null && d.specialtyId != _specialtyFilter) return false;
      if (_search.isEmpty) return true;
      return d.name.toLowerCase().contains(_search) ||
          (d.specialtyName ?? '').toLowerCase().contains(_search) ||
          (d.qualifications ?? '').toLowerCase().contains(_search) ||
          (d.designation ?? '').toLowerCase().contains(_search);
    }).toList();
  }

  Future<void> _openDoctor(PublicDoctor doctor) async {
    setState(() {
      _openDoctorId = doctor.id;
      _isLoadingDetail = true;
      _detailError = null;
      _detail = null;
    });
    try {
      final repo = ref.read(publicBookingRepositoryProvider);
      final results = await Future.wait([repo.doctorDetail(doctor.id), repo.healthPackages()]);
      setState(() {
        _detail = results[0] as DoctorDetail;
        _packages = results[1] as List<HealthPackageOption>;
      });
    } on ApiException catch (e) {
      setState(() => _detailError = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoadingDetail = false);
    }
  }

  void _closeDoctor() => setState(() {
        _openDoctorId = null;
        _detail = null;
        _detailError = null;
      });

  @override
  Widget build(BuildContext context) {
    if (_openDoctorId != null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _closeDoctor),
          title: const Text('Book a Doctor'),
        ),
        body: _isLoadingDetail
            ? const Center(child: CircularProgressIndicator())
            : _detailError != null
                ? Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_detailError!))
                : _detail == null
                    ? const SizedBox.shrink()
                    : _DoctorProfileView(doctor: _detail!, packages: _packages),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Doctor')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error!))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search doctor or specialty...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (_specialties.length > 1) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int?>(
                        value: _specialtyFilter,
                        decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder()),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All departments')),
                          ..._specialties.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))),
                        ],
                        onChanged: (v) => setState(() => _specialtyFilter = v),
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (_filteredDoctors.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No doctors matched your filter.', style: TextStyle(color: Colors.grey))),
                      )
                    else
                      ..._filteredDoctors.map((doctor) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(10),
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.brand,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                              title: Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text([
                                if (doctor.specialtyName != null) doctor.specialtyName!,
                                if (doctor.designation != null) doctor.designation!,
                                'Tk ${doctor.consultationFee.toStringAsFixed(0)} · ${doctor.consultationMode}',
                              ].join(' · ')),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _openDoctor(doctor),
                            ),
                          )),
                  ],
                ),
    );
  }
}

class _Specialty {
  final int id;
  final String name;
  _Specialty(this.id, this.name);
}

class _DoctorProfileView extends ConsumerStatefulWidget {
  final DoctorDetail doctor;
  final List<HealthPackageOption> packages;
  const _DoctorProfileView({required this.doctor, required this.packages});

  @override
  ConsumerState<_DoctorProfileView> createState() => _DoctorProfileViewState();
}

class _DoctorProfileViewState extends ConsumerState<_DoctorProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  String _gender = Patient.genders.first;

  late DateTime _today;
  late Map<String, List<String>> _scheduleMap;
  late String _selectedDate;
  String? _selectedTime;
  String _mode = 'online';
  HealthPackageOption? _package;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _today = dateOnly(DateTime.now());
    _scheduleMap = buildDoctorScheduleMap(widget.doctor.schedules);
    _mode = widget.doctor.consultationMode == 'offline' ? 'offline' : 'online';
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

  bool get _isOffline => _mode == 'offline';

  List<String> _timesFor(String iso) => timesForDoctorDate(widget.doctor, iso, _scheduleMap);

  String _firstAvailableDate() {
    for (var offset = 0; offset < 30; offset++) {
      final d = _today.add(Duration(days: offset));
      final iso = toIsoDate(d);
      if (_timesFor(iso).isNotEmpty) return iso;
    }
    return toIsoDate(_today);
  }

  double get _totalFee => _package?.price ?? widget.doctor.consultationFee;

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
        'type': _isOffline ? 'home_collection' : 'appointment',
        'service_type': 'consultation',
        'service_area': _isOffline ? 'Dhaka' : 'Online',
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
        'gender': _gender,
        'age': int.tryParse(_age.text) ?? 0,
        if (_address.text.trim().isNotEmpty) 'patient_address': _address.text.trim(),
        'doctor_id': widget.doctor.id,
        if (_package != null) 'health_package_id': _package!.id,
        'preferred_date': _selectedDate,
        'preferred_time': _selectedTime,
        'subtotal': _totalFee,
        if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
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
    final doctor = widget.doctor;
    final times = _timesFor(_selectedDate);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) ErrorBanner(_error!),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.brand, borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(radius: 28, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 30)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doctor.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                          if (doctor.specialtyName != null)
                            Text(doctor.specialtyName!, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                          if (doctor.qualifications != null || doctor.designation != null)
                            Text([doctor.qualifications, doctor.designation].where((e) => e != null).join(' · '),
                                style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Fee', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        Text('Tk ${widget.doctor.consultationFee.toStringAsFixed(0)}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
                if (doctor.bio != null && doctor.bio!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(doctor.bio!, style: const TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (doctor.consultationMode == 'both') ...[
            const Text('Consultation mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ModeTile(
                    label: 'Online',
                    icon: Icons.videocam_outlined,
                    selected: _mode == 'online',
                    onTap: () => setState(() {
                      _mode = 'online';
                      _selectedTime = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ModeTile(
                    label: 'Offline / Home visit',
                    icon: Icons.home_outlined,
                    selected: _mode == 'offline',
                    onTap: () => setState(() {
                      _mode = 'offline';
                      _selectedTime = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          const Text('1. Select date & time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.brand)),
          const SizedBox(height: 10),
          BookingCalendarPicker(
            today: _today,
            selectedDate: _selectedDate,
            isDateAvailable: (d) => _timesFor(toIsoDate(d)).isNotEmpty,
            onDateSelected: (iso) => setState(() {
              _selectedDate = iso;
              _selectedTime = null;
            }),
            timeSlots: times,
            selectedTime: _selectedTime,
            onTimeSelected: (time) => setState(() => _selectedTime = time),
            availabilityNote: 'Highlighted dates show available appointment days for ${doctor.name}.',
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 8),
          if (_selectedTime == null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.brandLight),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Select a date & time slot above to enter patient information and confirm your appointment.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 12.5),
              ),
            )
          else ...[
            const Text('2. Patient information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.brand)),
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
              addressRequired: _isOffline,
            ),
            if (_isOffline && widget.packages.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<HealthPackageOption?>(
                value: _package,
                decoration: const InputDecoration(labelText: 'Add a health package (optional)', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None')),
                  ...widget.packages.map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('${p.name} — Tk ${p.price.toStringAsFixed(0)}', overflow: TextOverflow.ellipsis),
                      )),
                ],
                onChanged: (v) => setState(() => _package = v),
              ),
            ],
            const SizedBox(height: 18),
            LoadingButton(
              isLoading: _isSubmitting,
              onPressed: _submit,
              label: 'Confirm booking · Tk ${_totalFee.toStringAsFixed(0)}',
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ModeTile({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.cream : Colors.white,
          border: Border.all(color: selected ? AppColors.brand : AppColors.brandLight),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: selected ? AppColors.brand : Colors.grey),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: selected ? AppColors.brand : Colors.black87),
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
