import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/booking_assignment.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../assignment_repository.dart';

class AssignmentsScreen extends ConsumerStatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  ConsumerState<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends ConsumerState<AssignmentsScreen> {
  late final PagedListController<BookingAssignment> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(assignmentRepositoryProvider);
    _controller = PagedListController<BookingAssignment>(
      fetchPage: ({required page, query}) => repo.myAssignments(page: page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Jobs')),
      body: PagedListView<BookingAssignment>(
        controller: _controller,
        emptyMessage: 'No assignments yet.',
        itemBuilder: (context, assignment) {
          final booking = assignment.booking;
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(booking?.bookingCode ?? 'Booking #${assignment.bookingId}'),
              subtitle: Text([
                if (booking != null) booking.serviceType,
                if (booking?.preferredDate != null) booking!.preferredDate,
                if (booking?.name != null) booking!.name,
              ].where((e) => e.isNotEmpty).join(' · ')),
              trailing: StatusChip(assignment.assignmentStatus),
              onTap: () async {
                final updated = await context.push<BookingAssignment>('/assignments/detail', extra: assignment);
                if (updated != null) {
                  _controller.replaceItem((a) => a.id == updated.id, updated);
                }
              },
            ),
          );
        },
      ),
    );
  }
}
