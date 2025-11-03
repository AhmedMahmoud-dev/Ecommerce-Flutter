// auth_screen.dart

import 'package:ecommerce/auth_service.dart';
import 'package:ecommerce/auth_storage.dart';
import 'package:ecommerce/products_screen.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  // 1. ADD CONTROLLERS for live field access
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Form Fields (Only used for data storage after saving)
  String _name = '';
  String _email = '';
  String _password = '';
  String _rePassword = '';
  String _phone = '';

  bool _isLogin = true; // Toggle between Login and Register
  bool _isLoading = false;

  // Clean up controllers when the widget is disposed
  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // --- API Call and Navigation Logic ---
  Future<void> _submitAuth() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();
    setState(() {
      _isLoading = true;
    });

    try {
      final user = _isLogin
          ? await _authService.login(email: _email, password: _password)
          : await _authService.register(
              name: _name,
              email: _email,
              password: _password,
              rePassword: _rePassword,
              phone: _phone,
            );

      // 1. Save the token locally
      await AuthStorage.saveToken(user.token);

      // 2. Navigate to the main application and remove all previous routes
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const ProductsScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Widget Builders ---
  Widget _buildEmailField() {
    return TextFormField(
      // Use the controller
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(labelText: 'Email Address'),
      validator: (value) {
        if (value == null || value.isEmpty || !value.contains('@')) {
          return 'Please enter a valid email address.';
        }
        return null;
      },
      onSaved: (value) {
        _email = value!;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      // 2. Attach the controller to the main password field
      controller: _passwordController,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Password'),
      validator: (value) {
        if (value == null || value.length < 6) {
          return 'Password must be at least 6 characters long.';
        }
        return null;
      },
      onSaved: (value) {
        _password = value!;
      },
    );
  }

  Widget _buildRegisterFields() {
    return Column(
      children: [
        TextFormField(
          decoration: const InputDecoration(labelText: 'Full Name'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name.';
            }
            return null;
          },
          onSaved: (value) {
            _name = value!;
          },
        ),
        TextFormField(
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Confirm Password'),
          validator: (value) {
            // 3. FIX: Check the live value from the controller
            if (value == null ||
                value.isEmpty ||
                value != _passwordController.text) {
              return 'Passwords do not match.';
            }
            return null;
          },
          onSaved: (value) {
            _rePassword = value!;
          },
        ),
        TextFormField(
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Mobile Phone'),
          validator: (value) {
            if (value == null || value.length != 11) {
              return 'Please enter a valid 11-digit phone number.';
            }
            return null;
          },
          onSaved: (value) {
            _phone = value!;
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Login' : 'Create Account'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Logo/App Title
                Text(
                  _isLogin ? 'Welcome Back' : 'Join Our Store',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 30),

                // Email and Password fields are always visible
                _buildEmailField(),
                _buildPasswordField(),

                // Register-specific fields
                if (!_isLogin) _buildRegisterFields(),

                const SizedBox(height: 24),

                // Submit Button
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _submitAuth,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          _isLogin ? 'LOGIN' : 'REGISTER',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                const SizedBox(height: 16),

                // Toggle Button
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;
                      // Clear fields when toggling between forms for a cleaner experience
                      _formKey.currentState?.reset();
                      _passwordController.clear();
                      _emailController.clear();
                    });
                  },
                  child: Text(
                    _isLogin
                        ? 'Don\'t have an account? Register Now'
                        : 'Already have an account? Login',
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
