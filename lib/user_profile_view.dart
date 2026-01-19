import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileView extends StatefulWidget {
  final VoidCallback onLogout;
  const UserProfileView({super.key, required this.onLogout});

  @override
  State<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<UserProfileView> {
  final User? user = FirebaseAuth.instance.currentUser;
  
  // Controllers for editing
  bool isEditing = false;
  bool isLoading = true;
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _emergencyController;

  @override
  void initState() {
    super.initState();
    // Initialize with current Firebase data or defaults
   _nameController = TextEditingController(text: "");
  _phoneController = TextEditingController(text: "");
  _locationController = TextEditingController(text: "");
  _emergencyController = TextEditingController(text: "");
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    try {
      // Update Name in Firebase Auth
      await user?.updateDisplayName(_nameController.text);
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).set({
        'name': _nameController.text,
        'phone': _phoneController.text,
        'location': _locationController.text,
        'emergency_contact': _emergencyController.text,
      });
      
      setState(() => isEditing = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated Successfully!")),
      );
    } catch (e) {
      print("Error updating profile: $e");
    }
  }

  Future<void> _loadUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {

    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();

    if (doc.exists) {
      final data = doc.data();
      setState(() {
        _nameController.text = data?['name'] ?? '';
        _phoneController.text = data?['phone'] ?? '';
        _locationController.text = data?['location'] ?? '';
        _emergencyController.text = data?['emergency_contact'] ?? ''; 
        isLoading = false;
      });
    }
      else {
      setState(() {
      _nameController.text = currentUser.displayName ?? "New User";
      _phoneController.text = "+63 XXX YYY ZZZZ";
      _locationController.text = "Dumaguete City, Philippines";
      _emergencyController.text = "None Set";
      isLoading = false; 
    });
    }
    }
  }    

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text("Profile", style: TextStyle(color: Colors.white)),
        leading: const Icon(Icons.arrow_back, color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.white),
            onPressed: () {
              if (isEditing) {
                saveProfile();
              } else {
                setState(() => isEditing = true);
              }
            },
          ),
          PopupMenuButton<String>(
            icon:Icon(isEditing ? Icons.more_vert : Icons.logout, color: Colors.white),
            onSelected: (value) {
              if (value == 'logout') widget.onLogout();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'logout', child: Text("Logout")),
            ],
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundImage: NetworkImage('https://via.placeholder.com/150'), // Replace with actual image
            ),
            const SizedBox(height: 15),
            
            // Editable Name
            isEditing 
              ? TextField(controller: _nameController, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))
              : Text(_nameController.text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            
            const Text("Student", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 25),

            // Profile Info Cards
            _buildInfoTile(Icons.phone, "Phone", _phoneController),
            _buildInfoTile(Icons.email, "Email", TextEditingController(text: user?.email ?? ""), isEditable: false),
            _buildInfoTile(Icons.location_on, "Location", _locationController),
            _buildInfoTile(Icons.add_circle, "Emergency Contact", _emergencyController),

            const SizedBox(height: 30),
            
            // Action Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                icon: const Icon(Icons.warning),
                label: const Text("Report Incident / Accident", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, TextEditingController controller, {bool isEditable = true}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: Colors.blueGrey[50], child: Icon(icon, color: Colors.blueGrey)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
                  isEditing && isEditable
                    ? TextField(controller: controller, decoration: const InputDecoration(isDense: true, border: InputBorder.none))
                    : Text(controller.text, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}