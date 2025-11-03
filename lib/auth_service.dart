// auth_service.dart

import 'dart:convert';
import 'package:ecommerce/user_model.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final String loginApiUrl =
      "https://ecommerce.routemisr.com/api/v1/auth/signin";
  // The official Registration API URL
  final String registerApiUrl =
      "https://ecommerce.routemisr.com/api/v1/auth/signup";

  // --- Login Method (No Change) ---
  Future<User> login({required String email, required String password}) async {
    final response = await http.post(
      Uri.parse(loginApiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "password": password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['message'] == 'success') {
      final Map<String, dynamic> fullData = {
        'user': data['user'],
        'token': data['token'],
      };
      return User.fromJson(fullData);
    } else {
      String errorMessage =
          data['message'] ?? 'Login failed. Please check your credentials.';
      if (data['errors'] != null && data['errors']['msg'] != null) {
        errorMessage = data['errors']['msg'] as String;
      }
      throw Exception(errorMessage);
    }
  }

  // --- Registration Method (Updated Error Handling) ---
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String rePassword,
    required String phone,
  }) async {
    final response = await http.post(
      Uri.parse(registerApiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
        "rePassword": rePassword,
        "phone": phone,
      }),
    );

    final data = jsonDecode(response.body);

    // 1. SUCCESS CONDITION: Check for Status 200 AND message "success"
    if (response.statusCode == 200 && data['message'] == 'success') {
      // Return User object on success, allowing the UI to proceed with navigation
      final Map<String, dynamic> fullData = {
        'user': data['user'],
        'token': data['token'],
      };
      return User.fromJson(fullData);
    } else {
      // 2. FAILURE CONDITION: Extract the most meaningful error message
      String errorMessage = 'Registration failed. Please try again.';

      // Check for the main error message (e.g., 'fail' or 'Email already registered')
      if (data['message'] != null) {
        errorMessage = data['message'] as String;
      }

      // Check for validation errors nested under the 'errors' key (common in this API)
      if (data['errors'] != null && data['errors']['msg'] != null) {
        // This typically contains detailed validation errors like 'E-mail already in use'
        errorMessage = data['errors']['msg'] as String;
      }

      // If the API call returns successfully, but the logic fails (e.g., status 200, message: 'fail'),
      // we still treat it as an error by throwing the exception here.
      throw Exception(errorMessage);
    }
  }
}
