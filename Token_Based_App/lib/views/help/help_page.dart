import 'package:flutter/material.dart';
import 'faq_page.dart';
import 'tutorial_page.dart';
import 'contact_support_page.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildTile(
            context,
            title: 'FAQs',
            subtitle: 'Frequently Asked Questions',
            icon: Icons.question_answer,
            page: const FaqPage(),
          ),
          _buildTile(
            context,
            title: 'Tutorials',
            subtitle: 'Step-by-step guides',
            icon: Icons.school,
            page: const TutorialPage(),
          ),
          _buildTile(
            context,
            title: 'Contact Support',
            subtitle: 'Get in touch with our support team',
            icon: Icons.support_agent,
            page: const ContactSupportPage(),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget page,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}
