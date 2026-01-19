import 'package:flutter/material.dart';
import 'package:test_app/register_view.dart';
import 'login_view.dart';
import 'user_profile_view.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePage extends StatefulWidget {
 
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  
  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      return UserProfileView(onLogout: () async {
        await FirebaseAuth.instance.signOut();
        setState(() {});
      });
    } else {
      return LoginView(
        onLoginSuccess: () {
          setState(() {});
        },
        onRegisterSuccess: () {
          setState(() {});
        },
      );
    }
  }
}