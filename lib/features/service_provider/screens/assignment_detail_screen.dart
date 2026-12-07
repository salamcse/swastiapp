import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/booking_assignment.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/status_chip.dart';
import '../assignment_repository.dart';

class AssignmentDetailScreen extends ConsumerStatefulWidget {
  final BookingAssignment assignment;
  const AssignmentDetailScreen({super.key, required this.assignment});

  @override
  ConsumerState<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends ConsumerState<AssignmentDetailScreen> {
  late BookingAssignment _assignment;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _assignment = widget.assignment;
  }

  Future<void> _runAction(Future<BookingAssignment> Function() action) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final updated = await action();
      setState(() => _assignment = updated);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _reject() async {
    final reason = await _promptText(context, 'Reject assignment', 'Reason');
    if (reason == null || reason.isEmpty) return;
    final repo = ref.read(assignmentRepositoryProvider);
    await _runAction(() => repo.reject(_assignment.id, reason));
  }

  Future<void> _complete() async {
    final notes = await _promptText(context, 'Complete assignment', 'Handover notes (optional)', required: false);
    final repo = ref.read(assignmentRepositoryProvider);
    await _runAction(() => repo.complete(_assignment.id, notes: notes, patientConfirmation: true));
  }

  Future<String?> _promptText(BuildContext context, String title, String label, {bool required = true}) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: label), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (required && controller.text.trim().isEmpty) return;
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = _assignment.booking;
    final status = _assignment.assignmentStatus;

    return Scaffold(
      appBar: AppBar(title: Text(booking?.bookingCode ?? 'Assignment')),
      body: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context, _assignment);
          return false;
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(_error!),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Status', style: Theme.of(context).textTheme.titleMedium),
                StatusChip(status),
              ],
            ),
            const Divider(height: 24),
            if (booking != null) ..._bookingDetails(booking) else Text('Booking #${_assignment.bookingId}'),
            if (_assignment.rejectionReason != null) ...[
              const SizedBox(height: 12),
              Text('Rejection reason: ${_assignment.rejectionReason}'),
            ],
            const SizedBox(height: 32),
            if (status == 'pending') ...[
              LoadingButton(
                isLoading: _isLoading,
                label: 'Accept',
                onPressed: () => _runAction(() => ref.read(assignmentRepositoryProvider).accept(_assignment.id)),
              ),
              const SizedBox(height: 8),
              LoadingButton(isLoading: _isLoading, label: 'Reject', filled: false, onPressed: _reject),
            ] else if (status == 'accepted' || status == 'in_progress') ...[
              LoadingButton(isLoading: _isLoading, label: 'Mark complete', onPressed: _complete),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _bookingDetails(dynamic booking) {
    return [
      Text(booking.serviceType, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 8),
      _row('Patient', booking.name),
      _row('Phone', booking.phone),
      _row('Preferred date', '${booking.preferredDate} ${booking.preferredTime ?? ''}'),
      if (booking.serviceArea != null) _row('Area', booking.serviceArea!),
      if (booking.patientAddress != null) _row('Address', booking.patientAddress!),
      if (booking.referringDoctor != null) _row('Referring doctor', booking.referringDoctor!),
      if (booking.notes != null) _row('Notes', booking.notes!),
    ];
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
