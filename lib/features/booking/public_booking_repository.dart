import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/providers.dart';
import '../../models/public_booking.dart';

/// Public, unauthenticated self-service booking — mirrors the website's
/// /book-now, doctor list, lab test catalog, and /track-order. Works whether
/// or not the caller is logged in, same as visiting the website directly.
class PublicBookingRepository {
  final ApiClient _client;
  PublicBookingRepository(this._client);

  Future<List<PublicDoctor>> doctors({int? specialtyId}) async {
    try {
      final response = await _client.dio.get('/public/doctors', queryParameters: {
        if (specialtyId != null) 'specialty_id': specialtyId,
      });
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => PublicDoctor.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<LabTestItem>> labTests({String? category}) async {
    try {
      final response = await _client.dio.get('/public/lab-tests', queryParameters: {
        if (category != null) 'category': category,
      });
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => LabTestItem.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<DoctorDetail> doctorDetail(int id) async {
    try {
      final response = await _client.dio.get('/public/doctors/$id');
      return DoctorDetail.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<HealthPackageOption>> healthPackages() async {
    try {
      final response = await _client.dio.get('/public/health-packages');
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => HealthPackageOption.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<PublicBookingReceipt> createBooking(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/public/bookings', data: data);
      return PublicBookingReceipt.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<TrackedBooking?> trackOrder({required String code, required String phone}) async {
    try {
      final response = await _client.dio.get('/public/track-order', queryParameters: {
        'code': code,
        'phone': phone,
      });
      final data = response.data['data'];
      if (data == null) return null;
      return TrackedBooking.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final publicBookingRepositoryProvider =
    Provider<PublicBookingRepository>((ref) => PublicBookingRepository(ref.watch(apiClientProvider)));
