import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/paginated.dart';
import '../../core/providers.dart';
import '../../models/booking_assignment.dart';

class AssignmentRepository {
  final ApiClient _client;
  AssignmentRepository(this._client);

  Future<Paginated<BookingAssignment>> myAssignments({required int page, String? status}) async {
    try {
      final response = await _client.dio.get('/assignments', queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty) 'status': status,
      });
      return Paginated.fromJson(
        response.data as Map<String, dynamic>,
        (json) => BookingAssignment.fromJson(json),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<BookingAssignment> accept(int assignmentId) => _action('$assignmentId/accept', {});

  Future<BookingAssignment> reject(int assignmentId, String reason) =>
      _action('$assignmentId/reject', {'reason': reason});

  Future<BookingAssignment> complete(int assignmentId, {String? notes, bool? patientConfirmation}) => _action(
        '$assignmentId/complete',
        {
          if (notes != null) 'notes': notes,
          if (patientConfirmation != null) 'patient_confirmation': patientConfirmation,
        },
      );

  Future<BookingAssignment> _action(String path, Map<String, dynamic> data) async {
    try {
      final response = await _client.dio.post('/assignments/$path', data: data);
      return BookingAssignment.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final assignmentRepositoryProvider =
    Provider<AssignmentRepository>((ref) => AssignmentRepository(ref.watch(apiClientProvider)));
