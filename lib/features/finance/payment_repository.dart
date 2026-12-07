import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/payment.dart';

class PaymentRepository {
  final ApiClient _client;
  PaymentRepository(this._client);

  Future<Paginated<Payment>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/payments', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => Payment.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Payment> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post(
        '/payments',
        data: data,
        options: Options(headers: {'Idempotency-Key': _generateIdempotencyKey()}),
      );
      return Payment.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Payment> reverse(int id, String reason) async {
    try {
      final response = await _client.dio.post('/payments/$id/reverse', data: {'reason': reason});
      return Payment.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  String _generateIdempotencyKey() {
    final rand = Random();
    return '${DateTime.now().microsecondsSinceEpoch}-${rand.nextInt(1 << 32)}';
  }
}

final paymentRepositoryProvider =
    Provider<PaymentRepository>((ref) => PaymentRepository(ref.watch(apiClientProvider)));
