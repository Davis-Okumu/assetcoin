import 'package:flutter/material.dart';
import '../../widgets/forms/file_picker_input.dart';
import '../../widgets/forms/text_input.dart';

class KycVerificationPage extends StatefulWidget {
  const KycVerificationPage({super.key});

  @override
  State<KycVerificationPage> createState() => _KycVerificationPageState();
}

class _KycVerificationPageState extends State<KycVerificationPage> {
  final TextEditingController _nationalIdController = TextEditingController();
  String? _idDocumentPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KYC Verification')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextInput(
              controller: _nationalIdController,
              label: 'National ID Number',
            ),
            const SizedBox(height: 16),
            FilePickerInput(
              label: 'Upload ID Document',
              filePath: _idDocumentPath,
              onFilePicked: (path) {
                setState(() {
                  _idDocumentPath = path;
                });
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (_nationalIdController.text.isEmpty ||
                    _idDocumentPath == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fill all required fields')),
                  );
                  return;
                }
                // TODO: Submit KYC
              },
              child: const Text('Submit for Verification'),
            ),
          ],
        ),
      ),
    );
  }
}
