import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/invoice.dart';

class InvoiceRepository {
  final ApiClient _client;
  InvoiceRepository(this._client);

  Future<Paginated<Invoice>> list({required int page, String? query}) async {
    try {
      final response = await _client.dio.get('/invoices', queryParameters: {'page': page});
      return Paginated.fromJson(response.data as Map<String, dynamic>, (json) => Invoice.fromJson(json));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Invoice> show(int id) async {
    try {
      final response = await _client.dio.get('/invoices/$id');
      return Invoice.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Invoice> create(Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/invoices', data: data);
      return Invoice.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final invoiceRepositoryProvider =
    Provider<InvoiceRepository>((ref) => InvoiceRepository(ref.watch(apiClientProvider)));
