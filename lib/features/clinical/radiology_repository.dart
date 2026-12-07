import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/radiology_order.dart';

class RadiologyRepository {
  final ApiClient _client;
  RadiologyRepository(this._client);

  Future<Paginated<RadiologyOrder>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/radiology', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => RadiologyOrder.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<RadiologyOrder> update(int id, Map<String, dynamic> data) => _mutate('put', '/radiology/$id', data);

  Future<RadiologyOrder> verifyReport(int id) => _mutate('post', '/radiology/$id/verify-report', {});

  Future<RadiologyOrder> deliverReport(int id) => _mutate('post', '/radiology/$id/deliver-report', {});

  Future<RadiologyOrder> _mutate(String method, String path, Map<String, dynamic> data) async {
    try {
      final response =
          method == 'put' ? await _client.dio.put(path, data: data) : await _client.dio.post(path, data: data);
      return RadiologyOrder.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final radiologyRepositoryProvider =
    Provider<RadiologyRepository>((ref) => RadiologyRepository(ref.watch(apiClientProvider)));
