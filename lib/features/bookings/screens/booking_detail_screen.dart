import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/roles.dart';
import '../../../models/booking.dart';
import '../../../models/provider.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/loading_button.dart';
import '../../../widgets/status_chip.dart';
import '../../providers_admin/provider_repository.dart';
import '../booking_repository.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final int bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  Booking? _booking;
  bool _isLoading = true;
  bool _actionLoading = false;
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
    try {
      final booking = await ref.read(bookingRepositoryProvider).show(widget.bookingId);
      setState(() => _booking = booking);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _runAction(Future<Booking> Function() action) async {
    setState(() {
      _actionLoading = true;
      _error = null;
    });
    try {
      final updated = await action();
      setState(() => _booking = updated);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      setState(() => _actionLoading = false);
    }
  }

  Future<String?> _promptText(String title, String label) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: label), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => controller.text.trim().isEmpty ? null : Navigator.pop(context, controller.text.trim()),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProviderAndAssign() async {
    final repo = ref.read(providerRepositoryProvider);
    final result = await repo.list(page: 1);
    if (!mounted) return;
    final provider = await showDialog<ServiceProvider>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Assign provider'),
        children: result.items
            .map((p) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, p),
                  child: Text('${p.name} (${p.type})'),
                ))
            .toList(),
      ),
    );
    if (provider == null) return;
    await _runAction(() => ref.read(bookingRepositoryProvider).assign(_booking!.id, provider.id));
  }

  Future<void> _reschedule() async {
    final controller = TextEditingController(text: _booking!.preferredDate);
    final date = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'New date (YYYY-MM-DD)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Confirm')),
        ],
      ),
    );
    if (date == null || date.isEmpty) return;
    await _runAction(() => ref.read(bookingRepositoryProvider).reschedule(_booking!.id, date, null));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_booking == null) {
      return Scaffold(appBar: AppBar(), body: Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(_error ?? 'Not found')));
    }

    final booking = _booking!;
    final user = ref.watch(authControllerProvider).user;
    final roles = user?.roles ?? const [];
    final canCancel = Roles.any(roles, Roles.bookingCancel);
    final canDueException = Roles.any(roles, Roles.bookingDueException);

    return Scaffold(
      appBar: AppBar(title: Text(booking.bookingCode)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ErrorBanner(_error!),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [StatusChip(booking.status), StatusChip(booking.paymentStatus)],
            ),
            const Divider(height: 24),
            _row('Service', booking.serviceType),
            _row('Patient', booking.name),
            _row('Phone', booking.phone),
            _row('Email', booking.email),
            _row('Preferred', '${booking.preferredDate} ${booking.preferredTime ?? ''}'),
            if (booking.serviceArea != null) _row('Area', booking.serviceArea!),
            if (booking.patientAddress != null) _row('Address', booking.patientAddress!),
            if (booking.provider != null) _row('Provider', booking.provider!.name),
            const Divider(height: 24),
            _row('Subtotal', booking.subtotal.toStringAsFixed(2)),
            _row('Discount', booking.discount.toStringAsFixed(2)),
            _row('Visit charge', booking.visitCharge.toStringAsFixed(2)),
            _row('Tax', booking.taxAmount.toStringAsFixed(2)),
            _row('Total', booking.totalAmount.toStringAsFixed(2)),
            _row('Paid', booking.paidAmount.toStringAsFixed(2)),
            _row('Due', booking.dueAmount.toStringAsFixed(2)),
            if (booking.statusHistory.isNotEmpty) ...[
              const Divider(height: 24),
              Text('Timeline', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...booking.statusHistory.map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.circle, size: 10),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${h.previousStatus ?? '—'} → ${h.newStatus}'),
                              if (h.remarks != null) Text(h.remarks!, style: const TextStyle(color: Colors.grey)),
                              Text(
                                [h.changedBy, h.changedAt].where((e) => e != null).join(' · '),
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (booking.status == 'pending')
                  LoadingButton(
                    isLoading: _actionLoading,
                    label: 'Confirm',
                    onPressed: () => _runAction(() => ref.read(bookingRepositoryProvider).confirm(booking.id)),
                  ),
                if (booking.status == 'confirmed')
                  LoadingButton(isLoading: _actionLoading, label: 'Assign provider', onPressed: _pickProviderAndAssign),
                if (booking.status == 'assigned' || booking.status == 'in_progress')
                  LoadingButton(
                    isLoading: _actionLoading,
                    label: 'Mark complete',
                    onPressed: () => _runAction(() => ref.read(bookingRepositoryProvider).complete(booking.id)),
                  ),
                if (booking.status != 'completed' && booking.status != 'cancelled')
                  LoadingButton(isLoading: _actionLoading, filled: false, label: 'Reschedule', onPressed: _reschedule),
                if (canDueException && booking.dueAmount > 0)
                  LoadingButton(
                    isLoading: _actionLoading,
                    filled: false,
                    label: 'Approve due exception',
                    onPressed: () async {
                      final reason = await _promptText('Approve due exception', 'Reason');
                      if (reason == null || reason.isEmpty) return;
                      await _runAction(() => ref.read(bookingRepositoryProvider).approveDueException(booking.id, reason));
                    },
                  ),
                if (canCancel && booking.status != 'completed' && booking.status != 'cancelled')
                  LoadingButton(
                    isLoading: _actionLoading,
                    filled: false,
                    label: 'Cancel booking',
                    onPressed: () async {
                      final reason = await _promptText('Cancel booking', 'Reason');
                      if (reason == null || reason.isEmpty) return;
                      await _runAction(() => ref.read(bookingRepositoryProvider).cancel(booking.id, reason));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
