import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Picks a single file (used for NID front/back). Uses the system file
/// picker (Storage Access Framework on Android), which does not require a
/// runtime storage permission.
class SingleDocumentPickerField extends StatefulWidget {
  final String label;
  final File? value;
  final ValueChanged<File?> onChanged;
  final List<String> allowedExtensions;

  const SingleDocumentPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png'],
  });

  @override
  State<SingleDocumentPickerField> createState() => _SingleDocumentPickerFieldState();
}

class _SingleDocumentPickerFieldState extends State<SingleDocumentPickerField> {
  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.allowedExtensions,
    );
    final path = result?.files.single.path;
    if (path != null) widget.onChanged(File(path));
  }

  @override
  Widget build(BuildContext context) {
    final fileName = widget.value?.path.split('/').last;
    return InkWell(
      onTap: _pick,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: widget.label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.upload_file, color: AppColors.brand),
        ),
        child: Text(
          fileName ?? 'Tap to upload',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: fileName == null ? Colors.grey : null),
        ),
      ),
    );
  }
}

/// Picks multiple files (used for educational/training certificates).
class MultiDocumentPickerField extends StatefulWidget {
  final String label;
  final List<File> values;
  final ValueChanged<List<File>> onChanged;
  final List<String> allowedExtensions;

  const MultiDocumentPickerField({
    super.key,
    required this.label,
    required this.values,
    required this.onChanged,
    this.allowedExtensions = const ['pdf', 'jpg', 'jpeg', 'png'],
  });

  @override
  State<MultiDocumentPickerField> createState() => _MultiDocumentPickerFieldState();
}

class _MultiDocumentPickerFieldState extends State<MultiDocumentPickerField> {
  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.allowedExtensions,
      allowMultiple: true,
    );
    final paths = result?.paths.whereType<String>().toList() ?? [];
    if (paths.isNotEmpty) {
      widget.onChanged([...widget.values, ...paths.map((p) => File(p))]);
    }
  }

  void _remove(int index) {
    final updated = [...widget.values]..removeAt(index);
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...widget.values.asMap().entries.map((entry) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.description, color: AppColors.brand),
                title: Text(entry.value.path.split('/').last, overflow: TextOverflow.ellipsis),
                trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => _remove(entry.key)),
              ),
            )),
        OutlinedButton.icon(
          onPressed: _pick,
          icon: const Icon(Icons.add),
          label: const Text('Add file(s)'),
        ),
      ],
    );
  }
}
