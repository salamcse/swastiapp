import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../models/public_booking.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/status_chip.dart';
import '../public_booking_repository.dart';

class TrackOrderScreen extends ConsumerStatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  ConsumerState<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends ConsumerState<TrackOrderScreen> {
  final _code = TextEditingController();
  final _phone = TextEditingController();
  bool _isLoading = false;
  bool _searched = false;
  String? _error;
  TrackedBooking? _result;

  Future<void> _search() async {
    if (_code.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      setState(() => _error = 'Enter both booking code and phone number.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
      _searched = true;
    });
    try {
      final result = await ref.read(publicBookingRepositoryProvider).trackOrder(
            code: _code.text.trim(),
            phone: _phone.text.trim(),
          );
      setState(() => _result = result);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track your order')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) ErrorBanner(_error!),
          TextField(
            controller: _code,
            decoration: const InputDecoration(labelText: 'Booking code', border: OutlineInputBorder()),
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            decoration: const InputDecoration(labelText: 'Phone number', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          LoadingButton(isLoading: _isLoading, onPressed: _search, label: 'Track'),
          const SizedBox(height: 24),
          if (_searched && !_isLoading && _result == null && _error == null)
            const Center(child: Text('No matching booking found.')),
          if (_result != null) _ResultCard(booking: _result!),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final TrackedBooking booking;
  const _ResultCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(booking.bookingCode, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                StatusChip(booking.status),
              ],
            ),
            const SizedBox(height: 10),
            _row('Service', booking.serviceType),
            _row('Type', booking.type),
            if (booking.preferredDate != null) _row('Preferred', '${booking.preferredDate} ${booking.preferredTime ?? ''}'),
            if (booking.serviceArea != null) _row('Area', booking.serviceArea!),
            if (booking.patientAddress != null) _row('Address', booking.patientAddress!),
            if (booking.providerName != null) _row('Assigned to', '${booking.providerName} (${booking.providerType ?? ''})'),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
