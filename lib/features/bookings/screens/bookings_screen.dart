import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/paginated.dart';
import '../../../models/booking.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../booking_repository.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  late final PagedListController<Booking> _controller;
  String? _status;
  String? _serviceType;

  @override
  void initState() {
    super.initState();
    _controller = PagedListController<Booking>(fetchPage: _fetch);
  }

  Future<Paginated<Booking>> _fetch({required int page, String? query}) {
    final repo = ref.read(bookingRepositoryProvider);
    return repo.list(page: page, query: query, status: _status, serviceType: _serviceType);
  }

  void _applyFilters() => _controller.loadFirstPage(query: _controller.query);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await context.push<bool>('/bookings/new');
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip('All statuses', _status == null, () => setState(() { _status = null; _applyFilters(); })),
                ...Booking.statuses.map((s) => _filterChip(
                      s.replaceAll('_', ' '),
                      _status == s,
                      () => setState(() { _status = s; _applyFilters(); }),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip('All services', _serviceType == null, () => setState(() { _serviceType = null; _applyFilters(); })),
                ...Booking.serviceTypes.map((s) => _filterChip(
                      s,
                      _serviceType == s,
                      () => setState(() { _serviceType = s; _applyFilters(); }),
                    )),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Booking>(
              controller: _controller,
              showSearch: true,
              searchHint: 'Search bookings',
              emptyMessage: 'No bookings found.',
              itemBuilder: (context, booking) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(booking.bookingCode),
                  subtitle: Text('${booking.serviceType} · ${booking.name} · ${booking.preferredDate}'),
                  trailing: StatusChip(booking.status),
                  onTap: () async {
                    await context.push('/bookings/${booking.id}');
                    _controller.refresh();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
      );
}
