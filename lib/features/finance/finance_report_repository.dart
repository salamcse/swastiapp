import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/providers.dart';
import '../../models/finance_summary.dart';

class FinanceReportRepository {
  final ApiClient _client;
  FinanceReportRepository(this._client);

  Future<FinanceSummary> fetch() async {
    try {
      final response = await _client.dio.get('/finance/reports');
      return FinanceSummary.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final financeReportRepositoryProvider =
    Provider<FinanceReportRepository>((ref) => FinanceReportRepository(ref.watch(apiClientProvider)));
