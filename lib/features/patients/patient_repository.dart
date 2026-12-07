import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/booking.dart';
import '../../models/patient.dart';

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

  Future<List<Booking>> bookings(int patientId) async {
    try {
      final response = await _client.dio.get('/patients/$patientId/bookings');
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> reports(int patientId) async {
    try {
      final response = await _client.dio.get('/patients/$patientId/reports');
      final data = response.data['data'] as List? ?? [];
      return data.cast<Map<String, dynamic>>();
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
}

final patientRepositoryProvider =
    Provider<PatientRepository>((ref) => PatientRepository(ref.watch(apiClientProvider)));
