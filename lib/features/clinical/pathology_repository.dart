import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/pathology_order.dart';

class PathologyRepository {
  final ApiClient _client;
  PathologyRepository(this._client);

  Future<Paginated<PathologyOrder>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/pathology', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => PathologyOrder.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<PathologyOrder> update(int id, Map<String, dynamic> data) => _mutate('put', '/pathology/$id', data);

  Future<PathologyOrder> verifyReport(int id) => _mutate('post', '/pathology/$id/verify-report', {});

  Future<PathologyOrder> deliverReport(int id) => _mutate('post', '/pathology/$id/deliver-report', {});

  Future<PathologyOrder> _mutate(String method, String path, Map<String, dynamic> data) async {
    try {
      final response =
          method == 'put' ? await _client.dio.put(path, data: data) : await _client.dio.post(path, data: data);
      return PathologyOrder.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final pathologyRepositoryProvider =
    Provider<PathologyRepository>((ref) => PathologyRepository(ref.watch(apiClientProvider)));
