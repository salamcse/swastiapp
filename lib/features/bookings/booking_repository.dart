import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/booking.dart';

class BookingRepository {
  final ApiClient _client;
  BookingRepository(this._client);

  Future<Paginated<Booking>> list({
    required int page,
    String? query,
    String? status,
    String? serviceType,
    String? source,
  }) async {
    try {
      final response = await _client.dio.get('/bookings', queryParameters: {
        'page': page,
        if (query != null && query.isNotEmpty) 'q': query,
        if (status != null && status.isNotEmpty) 'status': status,
        if (serviceType != null && serviceType.isNotEmpty) 'service_type': serviceType,
        if (source != null && source.isNotEmpty) 'source': source,
      });
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => Booking.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Booking> show(int id) async {
    try {
      final response = await _client.dio.get('/bookings/$id');
      return Booking.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Booking> create(Map<String, dynamic> data) => _mutate('post', '/bookings', data);

  Future<Booking> update(int id, Map<String, dynamic> data) => _mutate('put', '/bookings/$id', data);

  Future<Booking> confirm(int id) => _mutate('post', '/bookings/$id/confirm', {});

  Future<Booking> assign(int id, int providerId) =>
      _mutate('post', '/bookings/$id/assign', {'provider_id': providerId});

  Future<Booking> reschedule(int id, String preferredDate, String? preferredTime) => _mutate(
      'post', '/bookings/$id/reschedule', {'preferred_date': preferredDate, if (preferredTime != null) 'preferred_time': preferredTime});

  Future<Booking> complete(int id) => _mutate('post', '/bookings/$id/complete', {});

  Future<Booking> cancel(int id, String reason) => _mutate('post', '/bookings/$id/cancel', {'reason': reason});

  Future<Booking> approveDueException(int id, String reason) =>
      _mutate('post', '/bookings/$id/due-exception', {'reason': reason});

  Future<Booking> _mutate(String method, String path, Map<String, dynamic> data) async {
    try {
      final response = method == 'post' ? await _client.dio.post(path, data: data) : await _client.dio.put(path, data: data);
      return Booking.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final bookingRepositoryProvider =
    Provider<BookingRepository>((ref) => BookingRepository(ref.watch(apiClientProvider)));
