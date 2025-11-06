import 'package:flutter/material.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FAQs')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildFaqTile(
            'What is tokenization?',
            'Tokenization converts real-world assets into digital tokens.',
          ),
          _buildFaqTile(
            'How do I use my wallet?',
            'You can deposit, withdraw, and track assets in your wallet.',
          ),
          _buildFaqTile(
            'How do I upload an asset?',
            'Go to Assets > Add New Asset and fill in the required fields.',
          ),
          _buildFaqTile(
            'How long does KYC approval take?',
            'Usually 24-48 hours, depending on verification workload.',
          ),
        ],
      ),
    );
  }

  Widget _buildFaqTile(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(padding: const EdgeInsets.all(8.0), child: Text(answer)),
      ],
    );
  }
}
