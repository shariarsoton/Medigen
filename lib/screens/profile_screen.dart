import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medigen/services/database_service.dart';
import 'login_screen.dart';
import 'appointments_screen.dart';
import 'edit_profile_screen.dart'; // Import Edit Screen

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final DatabaseService db = DatabaseService();

    if (user == null) return const Scaffold(body: Center(child: Text("Not logged in")));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text("Profile"), backgroundColor: const Color(0xFFF8F9FA), elevation: 0),
      body: StreamBuilder<Map<String, dynamic>>(
        // Listen to Firestore updates for this user
          stream: db.getUserData(user.uid),
          builder: (context, snapshot) {
            // Combine Firestore data with Auth data
            final userData = snapshot.data ?? {};
            final displayName = userData['name'] ?? user.displayName ?? "User";
            final email = user.email ?? "";
            final phone = userData['phone'] ?? "Add phone number";

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFFE0F7FA),
                    child: Icon(Icons.person, size: 50, color: Color(0xFF00BCD4)),
                  ),
                  const SizedBox(height: 16),
                  Text(displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text(email, style: const TextStyle(color: Colors.grey)),
                  if (userData['phone'] != null)
                    Text(phone, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),

                  const SizedBox(height: 30),

                  // --- Edit Profile Button ---
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(currentData: userData)));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF00BCD4),
                        elevation: 0,
                        side: const BorderSide(color: Color(0xFF00BCD4)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text("Edit Profile"),
                    ),
                  ),

                  const SizedBox(height: 30),

                  _buildMenuItem(
                      Icons.calendar_month,
                      "My Appointments",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppointmentsScreen(isHistory: false)))
                  ),
                  _buildMenuItem(
                      Icons.history,
                      "Medical History",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppointmentsScreen(isHistory: true)))
                  ),
                  _buildMenuItem(Icons.credit_card, "Payment Methods"),
                  _buildMenuItem(Icons.settings, "Settings", onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(currentData: userData)));
                  }),
                  _buildMenuItem(
                      Icons.logout,
                      "Logout",
                      isDestructive: true,
                      onTap: () async {
                        await FirebaseAuth.instance.signOut();
                        if(context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                      }
                  ),
                ],
              ),
            );
          }
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isDestructive = false, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))]),
      child: ListTile(
          onTap: onTap,
          leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: isDestructive ? Colors.red.withOpacity(0.1) : const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: isDestructive ? Colors.red : const Color(0xFF00BCD4))),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isDestructive ? Colors.red : Colors.black)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
      ),
    );
  }
}