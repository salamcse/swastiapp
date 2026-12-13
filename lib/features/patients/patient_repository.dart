import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/multipart_helper.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/booking.dart';
import '../../models/patient.dart';
import '../../models/patient_full_profile.dart';

class PatientRepository {
  final ApiClient _client;
  PatientRepository(this._client);

  Future<Paginated<Patient>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/patients', queryParameters: {
        'page': page,
        if (query != null && query.isNotEmpty) 'q': query,
      });
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => Patient.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Patient> show(int id) async {
    try {
      final response = await _client.dio.get('/patients/$id');
      return Patient.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Rich profile mirroring the web admin's patient show page: bookings,
  /// invoices, reports, complaints, feedback, consents, medical records,
  /// prescriptions, and addresses all in one call.
  Future<PatientFullProfile> showFull(int id) async {
    try {
      final response = await _client.dio.get('/patients/$id');
      return PatientFullProfile.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Booking>> bookings(int patientId) async {
    try {
      final response = await _client.dio.get('/patients/$patientId/bookings');
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Patient> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/patients', data: data);
      return Patient.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Patient> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.put('/patients/$id', data: data);
      return Patient.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> recordConsent(int patientId, {String? consentType, String? consentedBy}) async {
    try {
      await _client.dio.post('/patients/$patientId/consent', data: {
        if (consentType != null) 'consent_type': consentType,
        if (consentedBy != null) 'consented_by': consentedBy,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> addMedicalRecord(
    int patientId, {
    required String recordType,
    required String recordTitle,
    String? description,
    File? attachment,
  }) async {
    try {
      final formData = await MultipartBuilder.build(
        fields: {
          'record_type': recordType,
          'record_title': recordTitle,
          if (description != null && description.isNotEmpty) 'description': description,
        },
        singleFiles: attachment != null ? {'attachment': attachment} : {},
      );
      await _client.dio.post('/patients/$patientId/medical-records', data: formData);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> addAddress(
    int patientId, {
    required String addressType,
    required String addressLine,
    String? areaName,
    bool isDefault = false,
  }) async {
    try {
      await _client.dio.post('/patients/$patientId/addresses', data: {
        'address_type': addressType,
        'address_line': addressLine,
        if (areaName != null && areaName.isNotEmpty) 'area_name': areaName,
        'is_default': isDefault,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final patientRepositoryProvider =
    Provider<PatientRepository>((ref) => PatientRepository(ref.watch(apiClientProvider)));
