import '../../models/public_booking.dart';

/// Dart port of the website's booking date/schedule helpers (home-sample-collection.tsx
/// and doctor-profile.tsx) so the app computes the exact same available dates and time
/// slots as swastihealth.org.
const kDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const kDefaultDoctorTimes = ['10:00 AM', '11:00 AM', '12:00 PM', '04:00 PM', '05:00 PM'];
const kHomeVisitTimes = ['08:00 AM', '09:00 AM', '10:00 AM', '11:00 AM', '02:00 PM', '04:00 PM', '05:00 PM'];
const kHomeCollectionFee = 200.0;

String toIsoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Dart's DateTime.weekday is Mon=1..Sun=7; kDayNames is Sun-first like JS getDay().
String dayNameFor(DateTime d) => kDayNames[d.weekday % 7];

bool isFriday(DateTime d) => d.weekday == DateTime.friday;

String formatReadableDate(String iso) {
  if (iso.isEmpty) return '';
  final d = DateTime.parse(iso);
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
}

int? parseHm(String hm) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(hm.trim());
  if (m == null) return null;
  return int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!);
}

String formatTime12h(int totalMinutes) {
  final h24 = (totalMinutes ~/ 60) % 24;
  final m = totalMinutes % 60;
  final period = h24 >= 12 ? 'PM' : 'AM';
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
}

/// Mirrors getScheduleMapForDoctor: groups real DoctorSchedule rows by date,
/// expanding each start/end range into discrete slot_duration steps.
Map<String, List<String>> buildDoctorScheduleMap(List<DoctorScheduleSlot> schedules) {
  final map = <String, List<String>>{};
  for (final sch in schedules) {
    final start = parseHm(sch.startTime);
    final end = parseHm(sch.endTime);
    final step = sch.slotDuration.clamp(15, 60);
    final list = map[sch.availableDate] ?? <String>[];
    if (start != null && end != null && end > start) {
      for (var t = start; t < end && list.length < 12; t += step) {
        final formatted = formatTime12h(t);
        if (!list.contains(formatted)) list.add(formatted);
      }
    } else if (!list.contains(sch.startTime)) {
      list.add(sch.startTime);
    }
    map[sch.availableDate] = list;
  }
  return map;
}

/// Mirrors getTimesForDate: real schedule rows win, then per-day configured
/// ranges, then DEFAULT_TIMES gated by available_days.
List<String> timesForDoctorDate(DoctorDetail doctor, String iso, Map<String, List<String>> scheduleMap) {
  if (scheduleMap.containsKey(iso)) return scheduleMap[iso]!;

  final dayName = dayNameFor(DateTime.parse(iso));
  final dayRanges = doctor.dayTimeSlots[dayName];
  if (dayRanges != null && dayRanges.isNotEmpty) {
    final list = <String>[];
    for (final range in dayRanges) {
      final start = parseHm(range.start);
      final end = parseHm(range.end);
      if (start != null && end != null && end > start) {
        for (var t = start; t < end && list.length < 12; t += 60) {
          final formatted = formatTime12h(t);
          if (!list.contains(formatted)) list.add(formatted);
        }
      }
    }
    if (list.isNotEmpty) return list;
  }

  final allowed = doctor.availableDays.isNotEmpty
      ? doctor.availableDays.toSet()
      : {'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'};
  return allowed.contains(dayName) ? kDefaultDoctorTimes : [];
}

/// Radiology isn't backed by LabTest records on the backend (the website
/// hardcodes these 3 items too) — kept identical so prices/labels match.
class RadiologyItem {
  final String id;
  final String roman;
  final String label;
  final String subtitle;
  final double price;
  final List<String>? timeSlots;

  const RadiologyItem({
    required this.id,
    required this.roman,
    required this.label,
    required this.subtitle,
    required this.price,
    this.timeSlots,
  });
}

const kRadiologyItems = [
  RadiologyItem(
    id: 'radiology-xray',
    roman: 'i',
    label: 'X-Ray',
    subtitle: 'Portable digital Home X-Ray at your doorstep by licensed technician',
    price: 2500,
  ),
  RadiologyItem(
    id: 'radiology-ecg',
    roman: 'ii',
    label: 'ECG',
    subtitle: 'Portable 12-lead Home Elective ECG with specialist report',
    price: 1200,
  ),
  RadiologyItem(
    id: 'radiology-polysomnography',
    roman: 'iii',
    label: 'Polysomnography',
    subtitle: 'Home-based sleep study (Sleep Apnea Test) setup & reporting',
    price: 10000,
    timeSlots: ['09:00 PM – 09:00 AM'],
  ),
];
