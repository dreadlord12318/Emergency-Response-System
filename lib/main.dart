import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:test_app/home.dart';
import 'package:test_app/login_view.dart';
import 'package:test_app/profile.dart';
import 'package:test_app/report.dart';

void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
  runApp(const MyApp());
}

/* -------------------- APP ROOT -------------------- */
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int myIndex = 0;

  @override
  Widget build(BuildContext context) {
    List<Widget> widgetList = [
      const Home(),
      StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const ProfilePage();
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, size: 100, color: Colors.grey),
                  SizedBox(height: 20),
                  Text("Please log in to access your profile", style: TextStyle(fontSize: 18)),
                   SizedBox(height: 20),
                   ElevatedButton(style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding:  EdgeInsets.symmetric(horizontal: 24, vertical: 12),), 
                   onPressed: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LoginView(
                          onLoginSuccess: () => Navigator.pop(context),
                          onRegisterSuccess: () => Navigator.pop(context),
                        ),
                      ),
                    );
                   }, child: Text("Go to Login")),
                ],
              ),
            );
          }
        }
      ),
      const Report(),
    ];
    return MaterialApp(
      home: Scaffold(
        appBar: myIndex == 1 ? null :
        AppBar(
          backgroundColor: Colors.redAccent,
          title: const Text('CRASH APPLICATIOn')),
        body: Center(
          child: widgetList.elementAt(myIndex)
        ),

        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.black54,
          currentIndex: myIndex,
          onTap: (index){
            myIndex = index;
            setState(() {});
          },
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
          selectedItemColor: Colors.redAccent,
          unselectedItemColor: Colors.white,
        ),
      )
    );
      
  }
}