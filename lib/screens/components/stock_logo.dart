import 'package:flutter/material.dart';

class StockLogo extends StatelessWidget {
  final String symbol;
  const StockLogo({super.key, required this.symbol});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: Colors.blue.shade700,
      child: Text(
        symbol.characters.take(2).toString(),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
