import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';
import 'categories_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'developer_info_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;

  void _showEditProfileDialog(Map<String, dynamic> currentData) {
    final nameController = TextEditingController(text: currentData['name']);
    final phoneController = TextEditingController(text: currentData['phone']);
    final addressController = TextEditingController(text: currentData['address']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Edit Profile"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Full Name", prefixIcon: Icon(Icons.person)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: "Phone Number", prefixIcon: Icon(Icons.phone)),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: "Address", prefixIcon: Icon(Icons.home)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                // FIX: Capture the navigator before the async gap
                final navigator = Navigator.of(context);
                
                if (user != null) {
                  await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
                    'name': nameController.text,
                    'phone': phoneController.text,
                    'address': addressController.text,
                    'email': user!.email,
                  }, SetOptions(merge: true));
                }
                
                // FIX: Use the captured navigator safely
                if (navigator.mounted) {
                  navigator.pop();
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) return const Center(child: Text("Please Login"));

    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots(),
        builder: (context, snapshot) {
          Map<String, dynamic> userData = {};
          if (snapshot.hasData && snapshot.data!.exists) {
            userData = snapshot.data!.data() as Map<String, dynamic>;
          }

          final name = userData['name'] ?? "No Name Set";
          final phone = userData['phone'] ?? "No Phone";
          final address = userData['address'] ?? "No Address";
          final email = user!.email ?? "No Email";

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF3F51B5), width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 50,
                          backgroundColor: Color(0xFFE8EAF6), 
                          child: Icon(Icons.person, size: 50, color: Color(0xFF3F51B5)),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      Text(email, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: 140,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => _showEditProfileDialog(userData),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F51B5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text("Edit Profile", style: TextStyle(fontSize: 14, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
                
                const Align(alignment: Alignment.centerLeft, child: Text("Personal Info", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                const SizedBox(height: 10),
                _buildInfoCard(Icons.phone, phone),
                _buildInfoCard(Icons.home, address),

                const SizedBox(height: 30),
                
                const Align(alignment: Alignment.centerLeft, child: Text("Menu", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                const SizedBox(height: 10),

                _buildMenuTile(
                  icon: Icons.category_rounded, 
                  text: "Manage Categories", 
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesScreen()))
                ),
                
                _buildMenuTile(
                  icon: Icons.settings_rounded, 
                  text: "Settings", 
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))
                ),

                _buildMenuTile(
                  icon: Icons.help_outline_rounded, 
                  text: "Help & Support", 
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()))
                ),

                _buildMenuTile(
                  icon: Icons.code_rounded, 
                  text: "Developer Information", 
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeveloperInfoScreen()))
                ),

                const SizedBox(height: 20),
                
                _buildMenuTile(
                  icon: Icons.logout_rounded, 
                  text: "Log Out", 
                  isRed: true,
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                    }
                  }
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFE8EAF6), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF3F51B5), size: 20),
        ),
        title: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _buildMenuTile({required IconData icon, required String text, required VoidCallback onTap, bool isRed = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isRed ? const Color(0xFFFFEBEE) : const Color(0xFFE8EAF6), 
            borderRadius: BorderRadius.circular(10)
          ),
          child: Icon(icon, color: isRed ? Colors.red : const Color(0xFF3F51B5), size: 20),
        ),
        title: Text(text, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isRed ? Colors.red : Colors.black87)),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[400]),
      ),
    );
  }
}