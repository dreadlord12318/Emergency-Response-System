import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class RegisterView extends StatefulWidget {
  final VoidCallback onGoToLogin;
  final VoidCallback onLoginSuccess;
  final VoidCallback onRegisterSuccess; 

  const RegisterView({super.key, 
  required this.onGoToLogin,
  required this.onLoginSuccess, 
  required this.onRegisterSuccess, });

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
final TextEditingController _emailController = TextEditingController();
final TextEditingController _passwordController = TextEditingController();
final TextEditingController _nameController = TextEditingController();

@override
void dispose() {
  _nameController.dispose(); 
  _emailController.dispose();
  _passwordController.dispose();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {

    Future<void> signup() async {
      String email = _emailController.text.trim().toLowerCase();

      bool isValidDomain = email.endsWith('@gmail.com') || email.endsWith('@yahoo.com') || email.endsWith('@outlook.com');
      if (!isValidDomain) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please use a valid email domain (gmail.com, yahoo.com, outlook.com)")),
        );
        return; 
      }
      
      try {
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text,
          password: _passwordController.text,
        );

      await userCredential.user?.updateDisplayName(_nameController.text.trim());
        widget.onRegisterSuccess();

      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration failed: ${e.message}")),
        );
      }
      // Registration logic to be implemented
    }


    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Create Account", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
           TextField(controller: _nameController, decoration: InputDecoration(labelText: "Full Name", border: OutlineInputBorder())),
          const SizedBox(height: 16),
         TextField(controller: _emailController, decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder())),
          const SizedBox(height: 16),
          TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder())),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(onPressed: signup, child: const Text("Register")),
          ),
         Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Already have an account?"),
              TextButton(
                onPressed: widget.onGoToLogin, 
                child: const Text("Login"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}