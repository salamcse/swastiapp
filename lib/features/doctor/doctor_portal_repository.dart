import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/providers.dart';
import '../../models/doctor_portal.dart';

class DoctorPortalRepository {
  final ApiClient _client;
  DoctorPortalRepository(this._client);

  Future<DoctorPortalData> fetchPortal() async {
    try {
      final response = await _client.dio.get('/doctor/portal');
      return DoctorPortalData.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({DoctorPrescription prescription, String message})> createPrescription(Map<String, dynamic> payload) async {
    try {
      final response = await _client.dio.post('/doctor/prescriptions', data: payload);
      return (
        prescription: DoctorPrescription.fromJson(response.data['data'] as Map<String, dynamic>),
        message: (response.data['message'] as String?) ?? 'Prescription saved.',
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({DoctorPrescription prescription, String message})> updatePrescription(
    int id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _client.dio.put('/doctor/prescriptions/$id', data: payload);
      return (
        prescription: DoctorPrescription.fromJson(response.data['data'] as Map<String, dynamic>),
        message: (response.data['message'] as String?) ?? 'Prescription updated.',
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<String> deletePrescription(int id) async {
    try {
      final response = await _client.dio.delete('/doctor/prescriptions/$id');
      return (response.data['message'] as String?) ?? 'Draft removed.';
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<String> sendPrescriptionSms(int id) async {
    try {
      final response = await _client.dio.post('/doctor/prescriptions/$id/send-sms');
      return (response.data['message'] as String?) ?? 'Prescription SMS queued.';
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<PrescriptionPrintData> fetchPrescriptionForPrint(int id) async {
    try {
      final response = await _client.dio.get('/doctor/prescriptions/$id');
      final data = response.data['data'] as Map<String, dynamic>;
      final rawSite = data['site'];
      final siteMap = <String, String>{};
      if (rawSite is Map) {
        rawSite.forEach((k, v) {
          if (v != null) siteMap[k.toString()] = v.toString();
        });
      }
      return PrescriptionPrintData(
        prescription: DoctorPrescription.fromJson(data['prescription'] as Map<String, dynamic>),
        site: siteMap,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({DbPrescriptionTemplate template, String message})> createTemplate({
    required String name,
    required PrescriptionPadData padData,
  }) async {
    try {
      final response = await _client.dio.post('/doctor/prescription-templates', data: {
        'name': name,
        'pad_data': padData.toJson(),
      });
      return (
        template: DbPrescriptionTemplate.fromJson(response.data['data'] as Map<String, dynamic>),
        message: (response.data['message'] as String?) ?? 'Template saved.',
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<String> deleteTemplate(int id) async {
    try {
      final response = await _client.dio.delete('/doctor/prescription-templates/$id');
      return (response.data['message'] as String?) ?? 'Template deleted.';
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final doctorPortalRepositoryProvider =
    Provider<DoctorPortalRepository>((ref) => DoctorPortalRepository(ref.watch(apiClientProvider)));
