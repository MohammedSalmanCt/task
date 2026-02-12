import 'package:flutter/material.dart';

class OrderViewScreen extends StatelessWidget {
  final String orderId;
  final List<Map<String, dynamic>> items;
  final int totalAmount;
  final String paymentMethod;

  const OrderViewScreen({
    required this.orderId,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
  });


  @override
  Widget build(BuildContext context) {
    IconData getIconFromName(String name) {
      switch (name) {
        case 'headphones':
          return Icons.headphones;
        case 'watch':
          return Icons.watch;
        case 'laptop':
          return Icons.laptop;
        case 'cable':
          return Icons.cable;
        case 'phone_android':
          return Icons.phone_android;
        case 'speaker':
          return Icons.speaker;
        default:
          return Icons.device_unknown;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Order #$orderId"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Payment Method: $paymentMethod",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 12),

            // Order Items List
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => Divider(),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    leading: Icon(
                      getIconFromName(item['image']),
                      size: 40,
                      color: Colors.blue.shade700,
                    ),
                    title: Text(item['name']),
                    subtitle: Text(item['description']),
                    trailing: Text(
                      "AED ${item['price']}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  );
                },
              ),
            ),

            Divider(thickness: 1.5),
            SizedBox(height: 12),

            // Total Amount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  "AED $totalAmount",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
