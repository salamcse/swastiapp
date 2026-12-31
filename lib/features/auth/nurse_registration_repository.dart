import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/multipart_helper.dart';
import '../../core/providers.dart';

class NurseRegistrationRepository {
  final ApiClient _client;
  NurseRegistrationRepository(this._client);

  /// Mirrors the public website's /nurse-register form, including NID and
  /// certificate uploads (stored privately server-side, admin-reviewed).
  Future<void> register(
    Map<String, dynamic> fields, {
    required File nidFront,
    required File nidBack,
    required List<File> educationalCertificates,
    required List<File> trainingCertificates,
  }) async {
    try {
      final formData = await MultipartBuilder.build(
        fields: fields,
        singleFiles: {
          'nid_front': nidFront,
          'nid_back': nidBack,
        },
        multiFiles: {
          'educational_certificates': educationalCertificates,
          'training_certificates': trainingCertificates,
        },
      );
      await _client.dio.post('/nurse-register', data: formData);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final nurseRegistrationRepositoryProvider =
    Provider<NurseRegistrationRepository>((ref) => NurseRegistrationRepository(ref.watch(apiClientProvider)));
