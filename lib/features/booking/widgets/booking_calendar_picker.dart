import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../booking_schedule_utils.dart';

/// Shared monthly-calendar + time-slot picker used by both Book a Test and
/// Book a Doctor, mirroring the website's booking modal UI/behavior.
class BookingCalendarPicker extends StatefulWidget {
  final DateTime today;
  final String selectedDate;
  final bool Function(DateTime date) isDateAvailable;
  final ValueChanged<String> onDateSelected;
  final List<String> timeSlots;
  final String? selectedTime;
  final ValueChanged<String> onTimeSelected;
  final String availabilityNote;

  const BookingCalendarPicker({
    super.key,
    required this.today,
    required this.selectedDate,
    required this.isDateAvailable,
    required this.onDateSelected,
    required this.timeSlots,
    required this.selectedTime,
    required this.onTimeSelected,
    this.availabilityNote = '',
  });

  @override
  State<BookingCalendarPicker> createState() => _BookingCalendarPickerState();
}

class _BookingCalendarPickerState extends State<BookingCalendarPicker> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final d = DateTime.parse(widget.selectedDate);
    _month = DateTime(d.year, d.month, 1);
  }

  bool get _canGoPrev =>
      _month.year > widget.today.year || (_month.year == widget.today.year && _month.month > widget.today.month);

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta, 1));
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7; // Sun=0..Sat=6
    final todayIso = toIsoDate(widget.today);

    final cells = <_CalendarCell?>[];
    for (var i = 0; i < firstWeekday; i++) {
      cells.add(null);
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_month.year, _month.month, day);
      final iso = toIsoDate(date);
      final isPast = date.isBefore(dateOnly(widget.today));
      cells.add(_CalendarCell(
        iso: iso,
        day: day,
        available: !isPast && widget.isDateAvailable(date),
        isToday: iso == todayIso,
      ));
    }

    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _canGoPrev ? () => _changeMonth(-1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${monthNames[_month.month - 1]} ${_month.year}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_right)),
          ],
        ),
        Row(
          children: kDayNames
              .map((d) => Expanded(
                    child: Center(
                      child: Text(d, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cells.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4),
          itemBuilder: (context, index) {
            final cell = cells[index];
            if (cell == null) return const SizedBox.shrink();
            final isSelected = widget.selectedDate == cell.iso;
            return InkWell(
              onTap: cell.available ? () => widget.onDateSelected(cell.iso) : null,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.brand : (cell.available ? AppColors.cream : null),
                  borderRadius: BorderRadius.circular(8),
                  border: cell.isToday && !isSelected ? Border.all(color: AppColors.brand) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${cell.day}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : cell.available
                            ? AppColors.brandDark
                            : Colors.grey.shade400,
                  ),
                ),
              ),
            );
          },
        ),
        if (widget.availabilityNote.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(widget.availabilityNote, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
        const SizedBox(height: 16),
        const Row(
          children: [
            Icon(Icons.access_time, size: 16, color: AppColors.brand),
            SizedBox(width: 6),
            Text('Available time slots', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 4),
        Text(formatReadableDate(widget.selectedDate), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 10),
        if (widget.timeSlots.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.brandLight),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'No slots on this date. Pick another highlighted date.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.timeSlots.map((time) {
              final active = widget.selectedTime == time;
              return ChoiceChip(
                label: Text(time, style: TextStyle(fontSize: 12.5, color: active ? Colors.white : AppColors.brandDark)),
                selected: active,
                selectedColor: AppColors.brand,
                backgroundColor: AppColors.cream,
                onSelected: (_) => widget.onTimeSelected(time),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _CalendarCell {
  final String iso;
  final int day;
  final bool available;
  final bool isToday;
  _CalendarCell({required this.iso, required this.day, required this.available, required this.isToday});
}
