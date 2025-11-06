import 'package:flutter/material.dart';

class PrivacySettingsPage extends StatelessWidget {
  const PrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Profile Visible to Others'),
              value: true,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text('Share Activity Status'),
              value: false,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text('Allow Marketing Emails'),
              value: true,
              onChanged: (val) {},
            ),
          ],
        ),
      ),
    );
  }
}
