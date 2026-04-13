import 'package:flutter/material.dart';
import 'package:medigen/services/auth_service.dart';
import '../main.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _auth = AuthService();
  bool _isLoading = false;

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _auth.signIn(_emailController.text, _passwordController.text);
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainLayout()));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Login Failed: $e"), backgroundColor: Colors.red));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(padding: const EdgeInsets.all(24), decoration: const BoxDecoration(color: Color(0xFFE0F7FA), shape: BoxShape.circle), child: const Icon(Icons.medical_services, size: 60, color: Color(0xFF00BCD4))),
                  const SizedBox(height: 32),
                  const Text("Welcome to MediGen", textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Find your doctor and book instantly", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
                  const SizedBox(height: 48),
                  TextFormField(controller: _emailController, keyboardType: TextInputType.emailAddress, validator: (val) => val!.isEmpty ? "Please enter email" : null, decoration: const InputDecoration(hintText: "Email", prefixIcon: Icon(Icons.email_outlined))),
                  const SizedBox(height: 16),
                  TextFormField(controller: _passwordController, obscureText: true, validator: (val) => val!.length < 6 ? "Password must be 6+ chars" : null, decoration: const InputDecoration(hintText: "Password", prefixIcon: Icon(Icons.lock_outline))),
                  const SizedBox(height: 32),
                  ElevatedButton(onPressed: _isLoading ? null : _handleLogin, child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Login", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text("Don't have an account? "), GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupScreen())), child: const Text("Create an account", style: TextStyle(color: Color(0xFF00BCD4), fontWeight: FontWeight.bold)))]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}