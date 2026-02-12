import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:task/features/home/controller/controller.dart';
import '../../../model/orderModel.dart';
import '../services/notification_services.dart';
import '../services/webcommerce.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedPaymentMethod = "stripe";
  int cartTotalPrice = 5000;
  bool paymentSuccessful = false;

  // Sample product list
  final List<Map<String, dynamic>> products = [
    {
      'id': 1,
      'name': 'Wireless Headphones',
      'price': 299,
      'image': 'headphones',
      'description': 'Premium sound quality',
      'inCart': false,
    },
    {
      'id': 2,
      'name': 'Smart Watch',
      'price': 499,
      'image': 'watch',
      'description': 'Fitness tracking',
      'inCart': false,
    },
    {
      'id': 3,
      'name': 'Laptop Stand',
      'price': 79,
      'image': "laptop",
      'description': 'Ergonomic design',
      'inCart': false,
    },
    {
      'id': 4,
      'name': 'USB-C Cable',
      'price': 29,
      'image': "cable",
      'description': 'Fast charging',
      'inCart': false,
    },
    {
      'id': 5,
      'name': 'Phone Case',
      'price': 39,
      'image': "phone_android",
      'description': 'Protective cover',
      'inCart': false,
    },
    {
      'id': 6,
      'name': 'Bluetooth Speaker',
      'price': 149,
      'image': "speaker",
      'description': '360° sound',
      'inCart': false,
    },
  ];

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

  List<Map<String, dynamic>> get cartItems =>
      products.where((product) => product['inCart'] == true).toList();

  int get cartTotal => cartItems.fold(
      0, (sum, item) => sum + (item['price'] as int));

  void toggleCart(int productId) {
    setState(() {
      final product = products.firstWhere((p) => p['id'] == productId);
      product['inCart'] = !product['inCart'];
      cartTotalPrice = cartTotal;
    });
  }
  void clearCart() {
    setState(() {
      for (var product in products) {
        product['inCart'] = false;
      }
      cartTotalPrice = 0;
    });
  }


  Future<bool> startStripePayment() async {
    try {
      final paymentIntent = await WooCommerceService.createPaymentIntent(
        amount: cartTotalPrice,
        currency: "aed",
        description: "Order Payment",
      );

      final clientSecret = paymentIntent["client_secret"];

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: "Organic Store",
          paymentIntentClientSecret: clientSecret,
        ),
      );

      await Stripe.instance.presentPaymentSheet();
      return true;
    } catch (e) {
      return false;
    }
  }


  // -----------------------------------
// Example checkout function in any screen
  Future<void> processCheckout(WidgetRef ref,OrderModel order) async {
    paymentSuccessful = false;

    if (selectedPaymentMethod == "stripe") {
      final success = await startStripePayment(); // Your Stripe function
      if (success) {
        paymentSuccessful = true;

        // Create the order
        String? orderId = await ref
            .read(authControllerProvider.notifier)
            .createOrder(order: order, context: context);

        if (orderId != null) {
          // Trigger local notification with the actual order ID
          await LocalNotificationService.showNotification(orderId);
          clearCart();
        }

        Navigator.pop(context);
      }
    } else {
      // Other payment method
      String? orderId = await ref
          .read(authControllerProvider.notifier)
          .createOrder(order: order, context: context);
print("ssssssssssssssssssssssss$orderId");
      if (orderId != null) {
        await LocalNotificationService.showNotification(orderId);
        clearCart();
      }
      Navigator.pop(context);
    }
  }




  void showPaymentBottomSheet(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title
              Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Select your preferred payment option',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 24),

              // Order Summary
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'AED $cartTotalPrice',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Payment Options
              PaymentOptionTile(
                icon: Icons.credit_card,
                title: 'Credit/Debit Card',
                subtitle: 'Pay securely with Stripe',
                value: 'stripe',
                groupValue: selectedPaymentMethod,
                onChanged: (value) {
                  setModalState(() {
                    selectedPaymentMethod = value!;
                  });
                  setState(() {
                    selectedPaymentMethod = value!;
                  });
                },
              ),
              SizedBox(height: 12),
              PaymentOptionTile(
                icon: Icons.local_shipping,
                title: 'Cash on Delivery',
                subtitle: 'Pay when you receive',
                value: 'cod',
                groupValue: selectedPaymentMethod,
                onChanged: (value) {
                  setModalState(() {
                    selectedPaymentMethod = value!;
                  });
                  setState(() {
                    selectedPaymentMethod = value!;
                  });
                },
              ),
              SizedBox(height: 24),

              // Place Order Button
              Consumer(
                builder: (context,ref,child) {
                  print("wwwwwwwwwwwwwwwwww${order.toMap()}");
                  return ElevatedButton(
                    onPressed:() =>  processCheckout(ref,order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Place Order',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          // Cart Icon with Badge
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart, color: Colors.black),
                onPressed: () {
                  if (cartItems.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Your cart is empty')),
                    );
                  }
                },
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${cartItems.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Consumer(
            builder: (context, ref, child) {
              return IconButton(
                tooltip: "Logout",
                icon: Icon(Icons.logout, color: Colors.black),
                onPressed: () async {
                  ref
                      .watch(authControllerProvider.notifier)
                      .logout(context: context);
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Products Grid
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.6,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final isInCart = product['inCart'] as bool;

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            getIconFromName(product['image']),
                            size: 60,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                      // Product Details
                      Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product['name'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4),
                            Text(
                              product['description'],
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'AED ${product['price']}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => toggleCart(product['id']),
                                  child: Container(
                                    padding: EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: isInCart
                                          ? Colors.green
                                          : Colors.blue.shade700,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isInCart ? Icons.check : Icons.add,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Purchase Button
          if (cartItems.isNotEmpty)
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Amount',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'AED $cartTotal',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${cartItems.length} items',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (cartItems.isEmpty) return;

                        // Generate the OrderModel from the cart
                        final order = OrderModel(
                          items: cartItems.map((item) => {
                            'id': item['id'],
                            'name': item['name'],
                            'price': item['price'],
                            'image': (item['image']), // store codePoint
                            'description': item['description'],
                          }).toList(),
                          totalAmount: cartTotalPrice,
                          paymentMethod: selectedPaymentMethod,
                          createdAt: DateTime.now(),
                        );

                        // Pass it to the checkout function
                        showPaymentBottomSheet( order);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: Size(double.infinity, 50),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_bag),
                          SizedBox(width: 8),
                          Text(
                            'Proceed to Checkout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Custom Payment Option Tile Widget
class PaymentOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  const PaymentOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.blue.shade700 : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? Colors.blue.shade50 : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blue.shade700
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: Colors.blue.shade700,
            ),
          ],
        ),
      ),
    );
  }
}