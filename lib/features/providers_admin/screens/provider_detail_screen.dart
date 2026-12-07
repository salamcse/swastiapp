import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_exception.dart';
import '../../../models/booking_assignment.dart';
import '../../../models/provider.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/status_chip.dart';
import '../provider_repository.dart';

class ProviderDetailScreen extends ConsumerStatefulWidget {
  final int providerId;
  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  ConsumerState<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends ConsumerState<ProviderDetailScreen> {
  ServiceProvider? _provider;
  List<BookingAssignment> _assignments = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final repo = ref.read(providerRepositoryProvider);
    try {
      final provider = await repo.show(widget.providerId);
      final assignments = await repo.assignments(widget.providerId);
      setState(() {
        _provider = provider;
        _assignments = assignments;
      });
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_provider == null) {
      return Scaffold(appBar: AppBar(), body: Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error ?? 'Not found')));
    }

    final provider = _provider!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(provider.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final updated = await context.push<bool>('/providers/${provider.id}/edit', extra: provider);
                if (updated == true) _load();
              },
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Details'), Tab(text: 'Assignments')]),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _row('Code', provider.providerCode),
                _row('Type', provider.type),
                _row('Phone', provider.phone),
                _row('Email', provider.email),
                if (provider.qualification != null) _row('Qualification', provider.qualification!),
                if (provider.registrationNumber != null) _row('Registration #', provider.registrationNumber!),
                _row('Verification', provider.verificationStatus),
                _row('Availability', provider.availabilityStatus),
                if (provider.serviceArea != null) _row('Service area', provider.serviceArea!),
                _row('Payment model', provider.paymentModel),
                _row('Commission rate', provider.commissionRate.toStringAsFixed(2)),
                _row('Active', provider.isActive ? 'Yes' : 'No'),
              ],
            ),
            _assignments.isEmpty
                ? const Center(child: Text('No assignments.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _assignments.length,
                    itemBuilder: (context, index) {
                      final a = _assignments[index];
                      return Card(
                        child: ListTile(
                          title: Text(a.booking?.bookingCode ?? 'Booking #${a.bookingId}'),
                          subtitle: Text(a.assignedAt ?? ''),
                          trailing: StatusChip(a.assignmentStatus),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 130, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
