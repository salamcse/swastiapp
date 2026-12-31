import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/multipart_helper.dart';
import '../../core/providers.dart';
import '../../models/nurse_portal.dart';

/// Nurse self-service: own profile (GET/POST /nurse/profile) and booked
/// visits (the shared /assignments endpoints, already role-gated for nurses).
class NursePortalRepository {
  final ApiClient _client;
  NursePortalRepository(this._client);

  Future<NurseProfile> fetchProfile() async {
    try {
      final response = await _client.dio.get('/nurse/profile');
      return NurseProfile.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({NurseProfile nurse, String message})> updateProfile(
    Map<String, dynamic> fields, {
    File? photo,
    File? cvFile,
    File? nidFront,
    File? nidBack,
    List<File> educationalCertificates = const [],
    List<File> trainingCertificates = const [],
  }) async {
    try {
      final formData = await MultipartBuilder.build(
        fields: fields,
        singleFiles: {
          if (photo != null) 'photo': photo,
          if (cvFile != null) 'cv_file': cvFile,
          if (nidFront != null) 'nid_front': nidFront,
          if (nidBack != null) 'nid_back': nidBack,
        },
        multiFiles: {
          if (educationalCertificates.isNotEmpty) 'educational_certificates': educationalCertificates,
          if (trainingCertificates.isNotEmpty) 'training_certificates': trainingCertificates,
        },
      );
      final response = await _client.dio.post('/nurse/profile', data: formData);
      return (
        nurse: NurseProfile.fromJson(response.data['data'] as Map<String, dynamic>),
        message: (response.data['message'] as String?) ?? 'Your nurse profile has been updated.',
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Uint8List> fetchOwnFileBytes(int fileId) async {
    try {
      final response = await _client.dio.get<List<int>>(
        '/nurse/files/$fileId',
        queryParameters: const {'inline': 1},
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<NurseAssignment>> fetchAssignments({String? status}) async {
    try {
      final response = await _client.dio.get('/assignments', queryParameters: {
        'per_page': 100,
        if (status != null && status.isNotEmpty) 'status': status,
      });
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => NurseAssignment.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<NurseAssignment> accept(int assignmentId) => _action('$assignmentId/accept', {});

  Future<NurseAssignment> reject(int assignmentId, String reason) =>
      _action('$assignmentId/reject', {'reason': reason});

  Future<NurseAssignment> complete(int assignmentId, {String? notes, bool? patientConfirmation}) => _action(
        '$assignmentId/complete',
        {
          if (notes != null) 'notes': notes,
          if (patientConfirmation != null) 'patient_confirmation': patientConfirmation,
        },
      );

  Future<NurseAssignment> _action(String path, Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/assignments/$path', data: data);
      return NurseAssignment.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final nursePortalRepositoryProvider =
    Provider<NursePortalRepository>((ref) => NursePortalRepository(ref.watch(apiClientProvider)));
