import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/expense.dart';

class ExpenseRepository {
  final ApiClient _client;
  ExpenseRepository(this._client);

  Future<Paginated<Expense>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/expenses', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => Expense.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Expense> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/expenses', data: data);
      return Expense.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Expense> approve(int id) async {
    try {
      final response = await _client.dio.post('/expenses/$id/approve');
      return Expense.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final expenseRepositoryProvider =
    Provider<ExpenseRepository>((ref) => ExpenseRepository(ref.watch(apiClientProvider)));
