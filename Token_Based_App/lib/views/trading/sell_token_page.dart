import 'package:flutter/material.dart';

class SellTokenPage extends StatelessWidget {
  const SellTokenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sell Tokens")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const TextField(
              decoration: InputDecoration(labelText: "Token Symbol"),
            ),
            const SizedBox(height: 10),
            const TextField(
              decoration: InputDecoration(labelText: "Amount to Sell"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: Implement sell token logic
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Tokens Sold Successfully!")),
                );
              },
              child: const Text("Sell Token"),
            ),
          ],
        ),
      ),
    );
  }
}
