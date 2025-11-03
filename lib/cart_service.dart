// lib/cart_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecommerce/auth_storage.dart';

class CartService {
  final String cartApiUrl = "https://ecommerce.routemisr.com/api/v1/cart";

  // Method to add a product to the cart (kept from last step)
  Future<Map<String, dynamic>> addProductToCart(String productId) async {
    final token = await AuthStorage.getToken();

    if (token == null) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final response = await http.post(
      Uri.parse(cartApiUrl),
      headers: {'Content-Type': 'application/json', 'token': token},
      body: jsonEncode({"productId": productId}),
    );

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['status'] == 'success') {
      return data;
    } else {
      String errorMessage = data['message'] ?? 'Failed to add product to cart.';
      throw Exception(errorMessage);
    }
  }

  // NEW METHOD: Retrieve the authenticated user's cart details
  Future<Map<String, dynamic>> getCart() async {
    final token = await AuthStorage.getToken();

    if (token == null) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final response = await http.get(
      Uri.parse(cartApiUrl),
      headers: {
        'Content-Type': 'application/json',
        // Set the Authorization header with the retrieved token
        'token': token,
      },
    );

    final data = jsonDecode(response.body);

    // This API returns 200/OK even if the cart is empty, but we check 'status'
    if (response.statusCode == 200 && data['status'] == 'success') {
      return data; // Returns cart details, number of items, and total price
    } else {
      String errorMessage = data['message'] ?? 'Failed to retrieve cart.';

      // If the cart is empty, the API sometimes returns a 404 or a message like "Cart not found"
      // We will handle the empty cart case in the UI separately.
      if (response.statusCode == 404) {
        return data; // Allow empty cart data to pass through for UI handling
      }

      throw Exception(errorMessage);
    }
  }
}
