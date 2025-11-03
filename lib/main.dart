import 'package:ecommerce/auth_screen.dart';
import 'package:ecommerce/auth_storage.dart';
import 'package:ecommerce/products_screen.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EcommerceApp());
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-commerce App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Use FutureBuilder to check authentication status before showing the app
      home: FutureBuilder<bool>(
        // Check if a token is stored locally
        future: AuthStorage.isUserLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show a simple loading screen while checking storage
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final bool isLoggedIn = snapshot.data ?? false;

          // If logged in, show the ProductsScreen. Otherwise, show the AuthScreen.
          return isLoggedIn ? const ProductsScreen() : const AuthScreen();
        },
      ),
    );
  }
}
