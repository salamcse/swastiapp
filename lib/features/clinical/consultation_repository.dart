import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/consultation.dart';

class ConsultationRepository {
  final ApiClient _client;
  ConsultationRepository(this._client);

  Future<Paginated<Consultation>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/consultations', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => Consultation.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Consultation> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.put('/consultations/$id', data: data);
      return Consultation.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final consultationRepositoryProvider =
    Provider<ConsultationRepository>((ref) => ConsultationRepository(ref.watch(apiClientProvider)));
