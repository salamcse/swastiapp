import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/providers.dart';
import '../../models/specialty.dart';

class DoctorRegistrationRepository {
  final ApiClient _client;
  DoctorRegistrationRepository(this._client);

  Future<List<Specialty>> specialties() async {
    try {
      final response = await _client.dio.get('/specialties');
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => Specialty.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Mirrors the public website's /doctor-register form. No photo upload
  /// here (kept out to avoid needing camera/storage permissions on mobile) —
  /// admins can still attach one later from the admin panel.
  Future<void> register(Map<String, dynamic> data) async {
    try {
      await _client.dio.post('/doctor-register', data: data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final doctorRegistrationRepositoryProvider =
    Provider<DoctorRegistrationRepository>((ref) => DoctorRegistrationRepository(ref.watch(apiClientProvider)));
