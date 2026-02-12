import 'dart:convert';
import 'package:http/http.dart' as http;

class WooCommerceService {

  static const String paymentIntentUrl =
      "https://pureandorganic.ae/wp-json/wc-flutter/v1/create-payment-intent";

  static Future<Map<String, dynamic>> createPaymentIntent({
    required int amount,
    required String currency,
    required String description,
  }) async {

    final response = await http.post(
      Uri.parse(paymentIntentUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "amount": amount,
        "currency": currency,
        "description": description,
      }),
    );

    return jsonDecode(response.body);
  }
}
