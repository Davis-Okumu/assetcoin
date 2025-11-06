import 'package:flutter/material.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Email Notifications'),
              value: true,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text('SMS Notifications'),
              value: false,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text('In-App Notifications'),
              value: true,
              onChanged: (val) {},
            ),
          ],
        ),
      ),
    );
  }
}
