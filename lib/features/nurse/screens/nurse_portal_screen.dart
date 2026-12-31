import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../../core/app_theme.dart';
import '../../../core/providers.dart';
import '../../../models/nurse_portal.dart';
import '../../../widgets/error_banner.dart';
import '../../../widgets/status_chip.dart';
import '../../../widgets/whatsapp_call_sheet.dart';
import '../nurse_portal_repository.dart';
import '../widgets/nurse_profile_panel.dart';
import 'nurse_settings_screen.dart';

/// Nurse Portal: booked visits (accept/reject/complete, mirroring the web's
/// provider self-service) plus the nurse's own profile, matching the Doctor
/// Portal's structure for the nurse role.
class NursePortalScreen extends ConsumerStatefulWidget {
  const NursePortalScreen({super.key});

  @override
  ConsumerState<NursePortalScreen> createState() => _NursePortalScreenState();
}

class _NursePortalScreenState extends ConsumerState<NursePortalScreen> {
  int _tabIndex = 0;

  NurseProfile? _profile;
  List<NurseAssignment> _assignments = [];
  bool _loading = true;
  String? _error;
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final repo = ref.read(nursePortalRepositoryProvider);
      final results = await Future.wait([repo.fetchProfile(), repo.fetchAssignments()]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as NurseProfile;
        _assignments = results[1] as List<NurseAssignment>;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.firstErrorOrMessage;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Something went wrong. Pull to refresh to try again.';
        _loading = false;
      });
    }
  }

  List<NurseAssignment> get _filteredAssignments => _statusFilter == 'all'
      ? _assignments
      : _assignments.where((a) => a.assignmentStatus == _statusFilter).toList();

  Future<void> _act(Future<NurseAssignment> Function() action) async {
    try {
      final updated = await action();
      setState(() {
        final idx = _assignments.indexWhere((a) => a.id == updated.id);
        if (idx != -1) _assignments[idx] = updated;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.firstErrorOrMessage)));
    }
  }

  Future<void> _reject(NurseAssignment assignment) async {
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject this visit'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder()),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, reasonCtrl.text.trim()), child: const Text('Reject')),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;
    await _act(() => ref.read(nursePortalRepositoryProvider).reject(assignment.id, reason));
  }

  Future<void> _complete(NurseAssignment assignment) async {
    final notesCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Complete this visit'),
        content: TextField(
          controller: notesCtrl,
          decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Mark complete')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _act(() => ref.read(nursePortalRepositoryProvider).complete(
          assignment.id,
          notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
          patientConfirmation: true,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _assignments.where((a) => a.assignmentStatus == 'pending').length;
    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F6),
      appBar: AppBar(
        backgroundColor: AppColors.tealDark,
        foregroundColor: Colors.white,
        title: Text(_tabIndex == 0 ? 'My Visits' : 'Nurse Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () => _load()),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Account & Password',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => NurseSettingsScreen(nurse: _profile)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _profile == null
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ErrorBanner(_error!),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () => _load(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : IndexedStack(
                  index: _tabIndex,
                  children: [
                    _buildVisitsTab(),
                    _profile == null
                        ? const SizedBox.shrink()
                        : NurseProfilePanel(nurse: _profile!, onProfileSaved: () => _load(silent: true)),
                  ],
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.local_hospital_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.local_hospital),
            ),
            label: 'My Visits',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildVisitsTab() {
    return RefreshIndicator(
      onRefresh: () => _load(silent: true),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Wrap(
            spacing: 8,
            children: [
              _filterChip('all', 'All'),
              for (final s in NurseAssignment.statuses) _filterChip(s, s.replaceAll('_', ' ')),
            ],
          ),
          const SizedBox(height: 12),
          if (_filteredAssignments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Text(
                  _assignments.isEmpty ? 'No visits assigned yet.' : 'No visits match this filter.',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ..._filteredAssignments.map(_buildAssignmentCard),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: ChoiceChip(
          label: Text(label, style: const TextStyle(fontSize: 12)),
          selected: _statusFilter == value,
          onSelected: (_) => setState(() => _statusFilter = value),
        ),
      );

  Widget _buildAssignmentCard(NurseAssignment a) {
    final booking = a.booking;
    final patient = booking?.patient;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking?.bookingCode ?? 'Booking #${a.bookingId}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                StatusChip(a.assignmentStatus),
              ],
            ),
            const SizedBox(height: 6),
            if (booking != null) ...[
              Text(
                [
                  booking.serviceType,
                  if (booking.preferredDate != null) booking.preferredDate!,
                  if (booking.preferredTime != null) booking.preferredTime!,
                ].where((e) => e.isNotEmpty).join(' · '),
                style: const TextStyle(fontSize: 12.5, color: AppColors.tealDark, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text('Patient: ${patient?.name ?? booking.name}', style: const TextStyle(fontSize: 13)),
              if ((patient?.phone ?? booking.phone)?.isNotEmpty == true)
                Text('Phone: ${patient?.phone ?? booking.phone}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if ((booking.patientAddress ?? patient?.address)?.isNotEmpty == true)
                Text('Address: ${booking.patientAddress ?? patient?.address}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (booking.notes?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('Notes: ${booking.notes}', style: const TextStyle(fontSize: 12)),
                ),
              if ((patient?.phone ?? booking.phone)?.isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: WhatsAppCallButton(
                    phone: (patient?.phone ?? booking.phone)!,
                    patientName: patient?.name ?? booking.name,
                    roomSeed: booking.bookingCode,
                  ),
                ),
              ],
            ],
            if (a.assignmentStatus == 'pending') ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      onPressed: () => _reject(a),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _act(() => ref.read(nursePortalRepositoryProvider).accept(a.id)),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ] else if (a.assignmentStatus == 'accepted' || a.assignmentStatus == 'in_progress') ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _complete(a),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Mark Complete'),
                ),
              ),
            ] else if (a.assignmentStatus == 'rejected' && a.rejectionReason?.isNotEmpty == true) ...[
              const SizedBox(height: 6),
              Text('Reason: ${a.rejectionReason}', style: const TextStyle(fontSize: 12, color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }
}
