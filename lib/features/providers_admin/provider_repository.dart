import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/booking_assignment.dart';
import '../../models/provider.dart';

class ProviderRepository {
  final ApiClient _client;
  ProviderRepository(this._client);

  Future<Paginated<ServiceProvider>> list({required int page, String? query, String? type}) async {
    try {
      final response = await _client.dio.get('/providers', queryParameters: {
        'page': page,
        if (query != null && query.isNotEmpty) 'q': query,
        if (type != null && type.isNotEmpty) 'type': type,
      });
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => ServiceProvider.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<ServiceProvider> show(int id) async {
    try {
      final response = await _client.dio.get('/providers/$id');
      return ServiceProvider.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<BookingAssignment>> assignments(int providerId) async {
    try {
      final response = await _client.dio.get('/providers/$providerId/assignments');
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => BookingAssignment.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<ServiceProvider> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/providers', data: data);
      return ServiceProvider.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<ServiceProvider> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.put('/providers/$id', data: data);
      return ServiceProvider.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final providerRepositoryProvider =
    Provider<ProviderRepository>((ref) => ProviderRepository(ref.watch(apiClientProvider)));
