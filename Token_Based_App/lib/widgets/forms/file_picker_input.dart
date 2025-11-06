import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FilePickerInput extends StatefulWidget {
  final String label;
  final void Function(String?) onFilePicked;

  const FilePickerInput({
    super.key,
    required this.label,
    required this.onFilePicked,
  });

  @override
  State<FilePickerInput> createState() => _FilePickerInputState();
}

class _FilePickerInputState extends State<FilePickerInput> {
  String? _fileName;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        FilePickerResult? result = await FilePicker.platform.pickFiles();
        if (result != null && result.files.isNotEmpty) {
          setState(() {
            _fileName = result.files.first.name;
          });
          widget.onFilePicked(result.files.first.path);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: widget.label,
          border: OutlineInputBorder(),
        ),
        child: Text(_fileName ?? 'Tap to select file'),
      ),
    );
  }
}
