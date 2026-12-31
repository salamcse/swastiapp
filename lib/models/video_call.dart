class VideoCallSession {
  final String appId;
  final String channel;
  final int uid;
  final String token;
  final int expiresIn;
  final String patientUrl;

  const VideoCallSession({
    required this.appId,
    required this.channel,
    required this.uid,
    required this.token,
    required this.expiresIn,
    required this.patientUrl,
  });

  factory VideoCallSession.fromJson(Map<String, dynamic> json) => VideoCallSession(
        appId: json['app_id']?.toString() ?? '',
        channel: json['channel']?.toString() ?? '',
        uid: (json['uid'] as num?)?.toInt() ?? 1,
        token: json['token']?.toString() ?? '',
        expiresIn: (json['expires_in'] as num?)?.toInt() ?? 3600,
        patientUrl: json['patient_url']?.toString() ?? '',
      );
}
