import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/video_call.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'providers.dart';

/// Starts an in-app Agora video consultation. The caller (doctor/nurse) joins
/// the returned channel natively via the Flutter app; `patientUrl` is a
/// browser link for the patient to join the same channel from their phone.
class VideoCallRepository {
  final ApiClient _client;
  VideoCallRepository(this._client);

  Future<VideoCallSession> startCall({String? seed}) async {
    try {
      final response = await _client.dio.post('/video-call/start', data: {
        if (seed != null && seed.isNotEmpty) 'seed': seed,
      });
      return VideoCallSession.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final videoCallRepositoryProvider =
    Provider<VideoCallRepository>((ref) => VideoCallRepository(ref.watch(apiClientProvider)));
