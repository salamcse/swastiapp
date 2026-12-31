import 'package:url_launcher/url_launcher.dart';

/// WhatsApp has no public API to programmatically start a video call — the
/// only supported integration is a click-to-chat deep link (`wa.me`). Tapping
/// it opens a WhatsApp chat with the given number; the doctor still has to
/// tap WhatsApp's own video-call icon inside that chat to actually start the
/// call. This normalizes a Bangladeshi or already-international number and
/// opens that chat, prefilled with a consultation-start message.
String normalizeBdPhone(String raw) {
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('0')) {
    digits = '880${digits.substring(1)}';
  } else if (digits.startsWith('1') && digits.length == 10) {
    digits = '880$digits';
  } else if (!digits.startsWith('880')) {
    digits = '880$digits';
  }
  return digits;
}

Future<bool> launchWhatsAppChat(String phone, {String? message}) async {
  final normalized = normalizeBdPhone(phone);
  if (normalized.length < 11) return false;

  final uri = Uri.https('wa.me', '/$normalized', message != null && message.isNotEmpty ? {'text': message} : null);
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
