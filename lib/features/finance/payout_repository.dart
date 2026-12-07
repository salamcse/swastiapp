import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/payout.dart';

class PayoutRepository {
  final ApiClient _client;
  PayoutRepository(this._client);

  Future<Paginated<ProviderPayout>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/payouts', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => ProviderPayout.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<ProviderPayout> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post(
        '/payouts',
        data: data,
        options: Options(headers: {'Idempotency-Key': '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}'}),
      );
      return ProviderPayout.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final payoutRepositoryProvider =
    Provider<PayoutRepository>((ref) => PayoutRepository(ref.watch(apiClientProvider)));
