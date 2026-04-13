import 'package:flutter/material.dart';
import 'package:medigen/models.dart';
import 'doctor_booking_screen.dart';
import 'doctor_detail_screen.dart';
import 'ai_assistant_screen.dart';
import 'blood_group_screen.dart';
import 'community_screen.dart';
import 'health_articles_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hello, John 👋", style: TextStyle(fontSize: 16, color: Colors.grey)),
            Text("Welcome Back", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
          ],
        ),
        centerTitle: false,
        actions: [IconButton(icon: const Icon(Icons.notifications_none, size: 28, color: Colors.black), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => showSearch(context: context, delegate: MediGenSearchDelegate()),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]),
                child: Row(children: [const Icon(Icons.search, color: Colors.black54, size: 26), const SizedBox(width: 12), Text("Search doctor, medicines...", style: TextStyle(color: Colors.grey.shade500, fontSize: 15))]),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: const Color(0xFF00BCD4), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: const Color(0xFF00BCD4).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))]),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Next Appointment", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.more_horiz, color: Colors.white, size: 16))]),
                  const SizedBox(height: 20),
                  Row(children: [CircleAvatar(radius: 25, backgroundImage: NetworkImage(doctors[0].imageUrl), backgroundColor: Colors.white), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(doctors[0].name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), Text(doctors[0].specialty, style: const TextStyle(color: Colors.white70))]))]),
                  const SizedBox(height: 20),
                  Container(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)), child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [Icon(Icons.calendar_today, color: Colors.white, size: 18), SizedBox(width: 8), Text("Tomorrow", style: TextStyle(color: Colors.white))]), Row(children: [Icon(Icons.access_time, color: Colors.white, size: 18), SizedBox(width: 8), Text("10:00 AM", style: TextStyle(color: Colors.white))])])),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildFeatureCard(context, title: "AI Health Assistant", description: "Get instant, helpful answers 24/7.", icon: Icons.chat_bubble_outline_rounded, iconColor: Colors.blue, bgColor: Colors.blue.shade50, destination: const AiAssistantScreen()),
            const SizedBox(height: 16),
            _buildFeatureCard(context, title: "Health Articles", description: "Read curated articles by experts.", icon: Icons.article_outlined, iconColor: Colors.orange, bgColor: Colors.orange.shade50, destination: const HealthArticlesScreen()),
            const SizedBox(height: 16),
            _buildFeatureCard(context, title: "Community Forum", description: "Connect and find support.", icon: Icons.people_outline_rounded, iconColor: Colors.purple, bgColor: Colors.purple.shade50, destination: const CommunityScreen()),
            const SizedBox(height: 16),
            _buildFeatureCard(context, title: "Blood Bank", description: "Find blood donors and save lives.", icon: Icons.bloodtype_outlined, iconColor: Colors.red, bgColor: Colors.red.shade50, destination: const BloodGroupScreen()),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, {required String title, required String description, required IconData icon, required Color iconColor, required Color bgColor, required Widget destination}) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => destination)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: iconColor, size: 28)), const SizedBox(height: 16), Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)), const SizedBox(height: 8), Text(description, style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5))]),
      ),
    );
  }
}

class MediGenSearchDelegate extends SearchDelegate {
  @override String get searchFieldLabel => 'Search doctors, hospitals...';
  String _getInitials(String name) { String initials = ""; if (name.startsWith("Dr. ")) { var parts = name.substring(4).split(' '); if (parts.length >= 2) initials = "${parts[0][0]}${parts[1][0]}"; else if (parts.isNotEmpty) initials = parts[0][0]; } else { var parts = name.split(' '); if (parts.length >= 2) initials = "${parts[0][0]}${parts[1][0]}"; else if (parts.isNotEmpty) initials = parts[0][0]; } return initials.toUpperCase(); }
  @override List<Widget>? buildActions(BuildContext context) => [if (query.isNotEmpty) IconButton(icon: const Icon(Icons.clear), onPressed: () { query = ''; showSuggestions(context); })];
  @override Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  @override Widget buildResults(BuildContext context) => _buildSearchResults(context);
  @override Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);
  Widget _buildSearchResults(BuildContext context) {
    final cleanQuery = query.toLowerCase();
    final matchingDoctors = doctors.where((doc) => doc.name.toLowerCase().contains(cleanQuery) || doc.specialty.toLowerCase().contains(cleanQuery) || doc.hospital.toLowerCase().contains(cleanQuery)).toList();
    final matchingHospitals = hospitals.where((hosp) => hosp.name.toLowerCase().contains(cleanQuery) || hosp.address.toLowerCase().contains(cleanQuery)).toList();
    if (cleanQuery.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search, size: 80, color: Colors.grey.shade200), const SizedBox(height: 16), const Text("Search for doctors or hospitals", style: TextStyle(color: Colors.grey, fontSize: 16))]));
    if (matchingDoctors.isEmpty && matchingHospitals.isEmpty) return Center(child: Text("No results found for '$query'", style: const TextStyle(color: Colors.grey)));
    return ListView(padding: const EdgeInsets.all(16), children: [if (matchingDoctors.isNotEmpty) ...[const Padding(padding: EdgeInsets.symmetric(vertical: 12.0), child: Text("Doctors", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF00BCD4)))), ...matchingDoctors.map((doc) { String initials = _getInitials(doc.name); return Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))]), child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFE0F7FA), child: Text(initials, style: const TextStyle(color: Color(0xFF009688), fontWeight: FontWeight.bold))), title: Text(doc.name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("${doc.specialty} • ${doc.hospital}"), const SizedBox(height: 4), const Row(children: [Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 14), SizedBox(width: 4), Text("Available Today", style: TextStyle(color: Color(0xFF4CAF50), fontSize: 12, fontWeight: FontWeight.bold))])]), onTap: () { close(context, null); Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc))); })); })], if (matchingHospitals.isNotEmpty) ...[const SizedBox(height: 16), const Padding(padding: EdgeInsets.symmetric(vertical: 12.0), child: Text("Hospitals", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF00BCD4)))), ...matchingHospitals.map((hosp) => Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))]), child: ListTile(leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(hosp.imageUrl, width: 50, height: 50, fit: BoxFit.cover)), title: Text(hosp.name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(hosp.address, maxLines: 1, overflow: TextOverflow.ellipsis), onTap: () => close(context, null))))]]);
  }
}