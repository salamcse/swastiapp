import 'dart:io';

import 'package:dio/dio.dart';

/// Builds multipart/form-data compatible with Laravel/PHP's array-field
/// convention (`key[]` for repeated values) from a mix of scalar fields,
/// list fields, single files, and list-of-files.
class MultipartBuilder {
  static Future<FormData> build({
    required Map<String, dynamic> fields,
    Map<String, File> singleFiles = const {},
    Map<String, List<File>> multiFiles = const {},
  }) async {
    final formData = FormData();

    fields.forEach((key, value) {
      if (value == null) return;
      if (value is List) {
        for (final item in value) {
          formData.fields.add(MapEntry('$key[]', item.toString()));
        }
      } else {
        formData.fields.add(MapEntry(key, value.toString()));
      }
    });

    for (final entry in singleFiles.entries) {
      formData.files.add(MapEntry(
        entry.key,
        await MultipartFile.fromFile(entry.value.path, filename: entry.value.path.split('/').last),
      ));
    }

    for (final entry in multiFiles.entries) {
      for (final file in entry.value) {
        formData.files.add(MapEntry(
          '${entry.key}[]',
          await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
        ));
      }
    }

    return formData;
  }
}
