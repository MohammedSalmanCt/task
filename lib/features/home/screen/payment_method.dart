import 'package:flutter/material.dart';

class PaymentMethods extends StatelessWidget {

  final Function(String) onSelect;

  const PaymentMethods({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        ListTile(
          title: const Text("Credit / Debit Card"),
          leading: const Icon(Icons.credit_card),
          onTap: () => onSelect("stripe"),
        ),

        ListTile(
          title: const Text("Cash on Delivery"),
          leading: const Icon(Icons.money),
          onTap: () => onSelect("cod"),
        ),
      ],
    );
  }
}
