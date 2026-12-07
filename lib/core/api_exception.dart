import 'package:dio/dio.dart';

/// Normalizes Laravel's error JSON — `{"message": "...", "errors": {field: [..]}}`
/// for 422s, `{"message": "..."}` for everything else — into one shape the UI
/// can render without caring which case it was.
class ApiException implements Exception {
  final String message;
  final Map<String, List<String>> errors;
  final int? statusCode;

  ApiException({required this.message, this.errors = const {}, this.statusCode});

  factory ApiException.fromDioError(DioException error) {
    final response = error.response;
    if (response == null) {
      return ApiException(message: 'Could not reach the server. Check your connection.');
    }

    final data = response.data;
    String message = 'Something went wrong (${response.statusCode}).';
    final errors = <String, List<String>>{};

    if (data is Map) {
      if (data['message'] is String) message = data['message'] as String;
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value is List) {
            errors[key.toString()] = value.map((e) => e.toString()).toList();
          }
        });
      }
    }

    return ApiException(message: message, errors: errors, statusCode: response.statusCode);
  }

  String get firstErrorOrMessage {
    if (errors.isNotEmpty) return errors.values.first.first;
    return message;
  }

  @override
  String toString() => firstErrorOrMessage;
}
