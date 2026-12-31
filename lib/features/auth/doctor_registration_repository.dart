import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/multipart_helper.dart';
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

  /// Mirrors the public website's /doctor-register form, including NID and
  /// certificate uploads (stored privately server-side, admin-reviewed).
  Future<void> register(
    Map<String, dynamic> fields, {
    File? photo,
    required File nidFront,
    required File nidBack,
    required List<File> educationalCertificates,
    required List<File> trainingCertificates,
  }) async {
    try {
      final formData = await MultipartBuilder.build(
        fields: fields,
        singleFiles: {
          if (photo != null) 'photo': photo,
          'nid_front': nidFront,
          'nid_back': nidBack,
        },
        multiFiles: {
          'educational_certificates': educationalCertificates,
          'training_certificates': trainingCertificates,
        },
      );
      await _client.dio.post('/doctor-register', data: formData);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final doctorRegistrationRepositoryProvider =
    Provider<DoctorRegistrationRepository>((ref) => DoctorRegistrationRepository(ref.watch(apiClientProvider)));
