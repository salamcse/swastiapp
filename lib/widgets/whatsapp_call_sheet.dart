import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_exception.dart';
import '../core/video_call_repository.dart';
import '../core/whatsapp_launcher.dart';
import '../features/video_call/video_call_screen.dart';
import '../models/video_call.dart';

/// Lets the doctor confirm or replace the patient's number, then either:
/// - Start a real in-app video consultation (Agora) — the doctor joins
///   natively right here, and a browser link for the patient is sent via a
///   prefilled WhatsApp message, or
/// - Fall back to a plain WhatsApp chat (WhatsApp itself can't be automated
///   to start a call — a human still has to tap WhatsApp's own video icon).
///
/// The push into [VideoCallScreen] happens here, using the caller's own
/// (stable) context, rather than inside the sheet itself — the sheet's
/// BuildContext isn't reliable to navigate from once WhatsApp has taken the
/// app to the background and back.
Future<void> showWhatsAppCallSheet(
  BuildContext context,
  WidgetRef ref, {
  required String initialPhone,
  String? patientName,
  String? roomSeed,
}) async {
  final phoneCtrl = TextEditingController(text: initialPhone);
  final messenger = ScaffoldMessenger.of(context);

  final session = await showModalBottomSheet<VideoCallSession>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => _CallSheetBody(
      phoneCtrl: phoneCtrl,
      patientName: patientName,
      roomSeed: roomSeed,
      messenger: messenger,
    ),
  );

  if (session != null && context.mounted) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VideoCallScreen(session: session, patientName: patientName)),
    );
  }
}

class _CallSheetBody extends ConsumerStatefulWidget {
  final TextEditingController phoneCtrl;
  final String? patientName;
  final String? roomSeed;
  final ScaffoldMessengerState messenger;

  const _CallSheetBody({
    required this.phoneCtrl,
    required this.patientName,
    required this.roomSeed,
    required this.messenger,
  });

  @override
  ConsumerState<_CallSheetBody> createState() => _CallSheetBodyState();
}

class _CallSheetBodyState extends ConsumerState<_CallSheetBody> {
  bool _starting = false;
  String? _error;

  Future<void> _startVideoCall() async {
    final phone = widget.phoneCtrl.text.trim();
    if (phone.isEmpty) return;
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final session = await ref.read(videoCallRepositoryProvider).startCall(seed: widget.roomSeed ?? widget.patientName);
      await launchWhatsAppChat(
        phone,
        message: 'Hi, this is your doctor from Swasti Health. Join your video consultation here: ${session.patientUrl}',
      );
      if (!mounted) return;
      Navigator.pop(context, session);
    } on ApiException catch (e) {
      setState(() => _error = e.firstErrorOrMessage);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _justOpenWhatsApp() async {
    final phone = widget.phoneCtrl.text.trim();
    if (phone.isEmpty) return;
    final opened = await launchWhatsAppChat(
      phone,
      message: 'Hi, this is your doctor from Swasti Health. Let\'s start our video consultation.',
    );
    if (!mounted) return;
    Navigator.pop(context);
    if (!opened) {
      widget.messenger.showSnackBar(
        const SnackBar(content: Text('Could not open WhatsApp. Is it installed?')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.video_call, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.patientName != null ? 'Video call · ${widget.patientName}' : 'Video call',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: widget.phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Patient or custom number',
              hintText: 'e.g. 01XXXXXXXXX',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1E8AAE)),
            onPressed: _starting ? null : _startVideoCall,
            icon: _starting
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.video_call),
            label: const Text('Start video call now'),
          ),
          const SizedBox(height: 6),
          Text(
            'Joins you into a live video call right here in the app, and sends the patient a WhatsApp message with a link to join from their phone.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.green.shade700, side: BorderSide(color: Colors.green.shade300)),
            onPressed: _starting ? null : _justOpenWhatsApp,
            icon: const Icon(Icons.chat_outlined, size: 18),
            label: const Text('Just open WhatsApp chat instead'),
          ),
          const SizedBox(height: 4),
          Text(
            'WhatsApp itself can\'t be automated to start a call — you\'d still tap WhatsApp\'s own video icon.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

/// Compact action button for appointment/visit cards.
class WhatsAppCallButton extends ConsumerWidget {
  final String phone;
  final String? patientName;
  final String? roomSeed;

  const WhatsAppCallButton({super.key, required this.phone, this.patientName, this.roomSeed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF1E8AAE), side: const BorderSide(color: Color(0xFF1E8AAE))),
      onPressed: () => showWhatsAppCallSheet(context, ref, initialPhone: phone, patientName: patientName, roomSeed: roomSeed),
      icon: const Icon(Icons.video_call, size: 16),
      label: const Text('Video Call', style: TextStyle(fontSize: 12)),
    );
  }
}
