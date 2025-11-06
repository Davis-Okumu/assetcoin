import 'package:flutter/material.dart';

class TokenDetailPage extends StatelessWidget {
  final String tokenSymbol;

  const TokenDetailPage({super.key, required this.tokenSymbol});

  @override
  Widget build(BuildContext context) {
    // Dummy token details
    final tokenDetails = {
      "name": "Asset Token",
      "symbol": tokenSymbol,
      "price": 150,
      "totalSupply": 1000,
      "owner": "User123",
    };

    return Scaffold(
      appBar: AppBar(title: Text("Token Details: ${tokenDetails['symbol']}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Name: ${tokenDetails['name']}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "Symbol: ${tokenDetails['symbol']}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "Price: \$${tokenDetails['price']}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "Total Supply: ${tokenDetails['totalSupply']}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "Owner: ${tokenDetails['owner']}",
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
