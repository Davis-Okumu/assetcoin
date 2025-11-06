import 'package:flutter/material.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: const Text('Account Information'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              title: const Text('Download Account Data'),
              trailing: const Icon(Icons.download),
              onTap: () {},
            ),
            ListTile(
              title: const Text('Deactivate/Delete Account'),
              trailing: const Icon(Icons.delete),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
