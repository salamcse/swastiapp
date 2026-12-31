import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../models/video_call.dart';

/// Full-screen in-app video consultation. The doctor/nurse joins natively
/// here via Agora; the patient joins the same channel from a browser page
/// (see [VideoCallSession.patientUrl], sent to them separately).
class VideoCallScreen extends StatefulWidget {
  final VideoCallSession session;
  final String? patientName;

  const VideoCallScreen({super.key, required this.session, this.patientName});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  RtcEngine? _engine;
  bool _joined = false;
  int? _remoteUid;
  bool _micOn = true;
  bool _camOn = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final statuses = await [Permission.camera, Permission.microphone].request();
    final granted = statuses.values.every((s) => s.isGranted);
    if (!granted) {
      if (mounted) setState(() => _error = 'Camera and microphone permission are required for the video call.');
      return;
    }

    final engine = createAgoraRtcEngine();
    await engine.initialize(RtcEngineContext(appId: widget.session.appId));

    engine.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) {
        if (mounted) setState(() => _joined = true);
      },
      onUserJoined: (connection, uid, elapsed) {
        if (mounted) setState(() => _remoteUid = uid);
      },
      onUserOffline: (connection, uid, reason) {
        if (mounted) setState(() => _remoteUid = null);
      },
      onError: (err, msg) {
        if (mounted) setState(() => _error = 'Call error: $msg');
      },
    ));

    await engine.enableVideo();
    // Agora doesn't reliably default to the loudspeaker for a video call on
    // every Android OEM skin — without this, audio can silently route to the
    // earpiece, which sounds like "no audio" to someone holding the phone
    // normally (not up to their ear) to look at the video.
    await engine.setEnableSpeakerphone(true);
    await engine.startPreview();
    await engine.joinChannel(
      token: widget.session.token,
      channelId: widget.session.channel,
      uid: widget.session.uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );

    if (mounted) setState(() => _engine = engine);
  }

  @override
  void dispose() {
    final engine = _engine;
    if (engine != null) {
      engine.leaveChannel();
      engine.release();
    }
    super.dispose();
  }

  Future<void> _toggleMic() async {
    await _engine?.muteLocalAudioStream(_micOn);
    setState(() => _micOn = !_micOn);
  }

  Future<void> _toggleCam() async {
    await _engine?.muteLocalVideoStream(_camOn);
    setState(() => _camOn = !_camOn);
  }

  Future<void> _switchCamera() => _engine?.switchCamera() ?? Future.value();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F1C),
      body: SafeArea(
        child: Stack(
          children: [
            if (_remoteUid != null && _engine != null)
              AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: _engine!,
                  canvas: VideoCanvas(uid: _remoteUid),
                  connection: RtcConnection(channelId: widget.session.channel),
                ),
              )
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_error == null) ...[
                      const CircularProgressIndicator(color: Colors.white54),
                      const SizedBox(height: 16),
                      Text(
                        _joined
                            ? 'Waiting for ${widget.patientName ?? 'the patient'} to join…'
                            : 'Connecting…',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(_error!, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                      ),
                  ],
                ),
              ),
            if (_engine != null)
              Positioned(
                top: 16,
                right: 16,
                child: SizedBox(
                  width: 110,
                  height: 150,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AgoraVideoView(
                      controller: VideoViewController(
                        rtcEngine: _engine!,
                        canvas: const VideoCanvas(uid: 0),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _circleButton(
                    icon: _micOn ? Icons.mic : Icons.mic_off,
                    active: _micOn,
                    onPressed: _toggleMic,
                  ),
                  const SizedBox(width: 16),
                  _circleButton(
                    icon: Icons.call_end,
                    background: Colors.red,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 16),
                  _circleButton(
                    icon: _camOn ? Icons.videocam : Icons.videocam_off,
                    active: _camOn,
                    onPressed: _toggleCam,
                  ),
                  const SizedBox(width: 16),
                  _circleButton(icon: Icons.cameraswitch, active: true, onPressed: _switchCamera),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool active = true,
    Color? background,
  }) {
    return InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background ?? (active ? Colors.white24 : Colors.red),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}
