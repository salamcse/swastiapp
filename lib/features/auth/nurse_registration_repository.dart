import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/providers.dart';

class NurseRegistrationRepository {
  final ApiClient _client;
  NurseRegistrationRepository(this._client);

  /// Mirrors the public website's /nurse-register form. No photo upload here
  /// (kept out to avoid needing camera/storage permissions on mobile).
  Future<void> register(Map<String, dynamic> data) async {
    try {
      await _client.dio.post('/nurse-register', data: data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final nurseRegistrationRepositoryProvider =
    Provider<NurseRegistrationRepository>((ref) => NurseRegistrationRepository(ref.watch(apiClientProvider)));
