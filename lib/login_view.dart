import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  final VoidCallback onLoginSuccess;
final VoidCallback onRegisterSuccess; 

const LoginView({
  super.key, 
  required this.onLoginSuccess, 
  required this.onRegisterSuccess, 
});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> signin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please fill in all fields")),
    );
    return; 
  }

  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: _emailController.text,
      password: _passwordController.text,
    );
    widget.onLoginSuccess();
  } on FirebaseAuthException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Login failed: ${e.message}")),
    );
  }
  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          //Logo
          Padding(padding: const EdgeInsets.only(bottom: 20),
          child: 
          Image.asset('assets/logo.jpg', height: 100),
          ),
          const Text("Login to Your Account", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true, // Hides the password
            decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: signin,
              child: const Text("Log In"),
              
            ),
          ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account?"),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegisterView(
                          onRegisterSuccess: widget.onRegisterSuccess,
                          onLoginSuccess: widget.onLoginSuccess,
                          onGoToLogin: () => Navigator.pop(context),
                        ),
                      ),
                    );
                  },
                  child: const Text("Register"),
                ),
              ],
          ),
        ],
      ),
      ),
    );
  }
}