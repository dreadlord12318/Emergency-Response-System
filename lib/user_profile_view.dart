import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    // Initialize with current Firebase data or defaults
    _nameController = TextEditingController(text: user?.displayName ?? "John Doe");
    _phoneController = TextEditingController(text: "+63 XXX YYY ZZZZ");
    _locationController = TextEditingController(text: "Dumaguete City, Philippines");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    try {
      // Update Name in Firebase Auth
      await user?.updateDisplayName(_nameController.text);
      
      setState(() => isEditing = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated Successfully!")),
      );
    } catch (e) {
      print("Error updating profile: $e");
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
            _buildInfoTile(Icons.add_circle, "Emergency Contact", TextEditingController(text: "+1 987 654 3210")),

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