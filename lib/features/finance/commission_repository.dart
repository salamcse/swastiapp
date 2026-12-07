import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/commission.dart';

class CommissionRepository {
  final ApiClient _client;
  CommissionRepository(this._client);

  Future<Paginated<ProviderCommission>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/commissions', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => ProviderCommission.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<ProviderCommission> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/commissions', data: data);
      return ProviderCommission.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<ProviderCommission> approve(int id) async {
    try {
      final response = await _client.dio.post('/commissions/$id/approve');
      return ProviderCommission.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final commissionRepositoryProvider =
    Provider<CommissionRepository>((ref) => CommissionRepository(ref.watch(apiClientProvider)));
