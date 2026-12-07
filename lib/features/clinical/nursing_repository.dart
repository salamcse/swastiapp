import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/nursing_visit.dart';

class NursingRepository {
  final ApiClient _client;
  NursingRepository(this._client);

  Future<Paginated<NursingVisit>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/nursing', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => NursingVisit.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<NursingVisit> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.put('/nursing/$id', data: data);
      return NursingVisit.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final nursingRepositoryProvider =
    Provider<NursingRepository>((ref) => NursingRepository(ref.watch(apiClientProvider)));
