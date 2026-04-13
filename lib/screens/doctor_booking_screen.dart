import 'package:flutter/material.dart';
import 'package:medigen/models.dart';
import 'doctor_detail_screen.dart';
import 'hospital_list_screen.dart';
import 'dashboard_screen.dart';

class DoctorBookingScreen extends StatefulWidget {
  const DoctorBookingScreen({super.key});

  @override
  State<DoctorBookingScreen> createState() => _DoctorBookingScreenState();
}

class _DoctorBookingScreenState extends State<DoctorBookingScreen> {
  String _selectedSpecialty = "All";
  final List<Map<String, dynamic>> _specialistCategories = [ {"name": "Cardiologist", "icon": Icons.favorite, "color": Colors.redAccent}, {"name": "Dermatologist", "icon": Icons.back_hand, "color": Colors.orange}, {"name": "Neurologist", "icon": Icons.psychology, "color": Colors.purple}, {"name": "Pediatrician", "icon": Icons.child_care, "color": Colors.blue}, {"name": "Dentist", "icon": Icons.face, "color": Colors.teal}, ];

  String _getInitials(String name) { String initials = ""; if (name.startsWith("Dr. ")) { var parts = name.substring(4).split(' '); if (parts.length >= 2) initials = "${parts[0][0]}${parts[1][0]}"; else if (parts.isNotEmpty) initials = parts[0][0]; } else { var parts = name.split(' '); if (parts.length >= 2) initials = "${parts[0][0]}${parts[1][0]}"; else if (parts.isNotEmpty) initials = parts[0][0]; } return initials.toUpperCase(); }

  @override
  Widget build(BuildContext context) {
    final List<Doctor> filteredList = _selectedSpecialty == "All" ? doctors : doctors.where((d) => d.specialty == _selectedSpecialty).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(leading: const Icon(Icons.arrow_back), title: const Text("Find Your Doctor"), centerTitle: true, backgroundColor: const Color(0xFFF8F9FA), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(onTap: () => showSearch(context: context, delegate: MediGenSearchDelegate()), child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]), child: const TextField(enabled: false, decoration: InputDecoration(hintText: "Search by name, specialty...", prefixIcon: Icon(Icons.search, size: 26), border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15))))),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Pick Your Specialist", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), if (_selectedSpecialty != "All") GestureDetector(onTap: () => setState(() => _selectedSpecialty = "All"), child: const Text("Clear Filter", style: TextStyle(color: Color(0xFF00BCD4), fontWeight: FontWeight.bold)))]),
            const SizedBox(height: 16),
            SizedBox(height: 130, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _specialistCategories.length, itemBuilder: (context, index) { final cat = _specialistCategories[index]; final isSelected = _selectedSpecialty == cat['name']; return GestureDetector(onTap: () => setState(() => _selectedSpecialty = isSelected ? "All" : cat['name']), child: Container(width: 110, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isSelected ? const Color(0xFF00BCD4) : Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))]), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isSelected ? Colors.white.withOpacity(0.2) : (cat['color'] as Color).withOpacity(0.1), shape: BoxShape.circle), child: Icon(cat['icon'], color: isSelected ? Colors.white : cat['color'], size: 30)), const SizedBox(height: 12), Text(cat['name'], textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : Colors.black87))]))); })),
            const SizedBox(height: 24),
            const Text("Nearby Hospitals", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(height: 180, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: hospitals.length, itemBuilder: (context, index) { final hosp = hospitals[index]; return Container(width: 220, margin: const EdgeInsets.only(right: 16, bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), child: Image.network(hosp.imageUrl, width: double.infinity, fit: BoxFit.cover))), Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(hosp.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), const SizedBox(height: 4), Text(hosp.distance, style: TextStyle(color: Colors.grey.shade500, fontSize: 13))])))])); })),
            const SizedBox(height: 24),
            Text(_selectedSpecialty == "All" ? "Top Rated Doctors" : "$_selectedSpecialty Specialists", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(height: 210, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: filteredList.length, itemBuilder: (context, index) { final doc = filteredList[index]; String initials = _getInitials(doc.name); return GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc))), child: Container(width: 160, margin: const EdgeInsets.only(right: 16, bottom: 8), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircleAvatar(radius: 30, backgroundColor: const Color(0xFFE0F7FA), child: Text(initials, style: const TextStyle(color: Color(0xFF009688), fontWeight: FontWeight.bold, fontSize: 18))), const SizedBox(height: 12), Text(doc.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), const SizedBox(height: 4), Text(doc.specialty, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)), const SizedBox(height: 8), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.star, color: Colors.amber, size: 16), Text(" ${doc.rating}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))]), const SizedBox(height: 4), const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 14), SizedBox(width: 2), Text("Available", style: TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.w600, fontSize: 10))])]))); })),
            const SizedBox(height: 24),
            const Text("All Doctors", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListView.builder(physics: const NeverScrollableScrollPhysics(), shrinkWrap: true, itemCount: filteredList.length, itemBuilder: (context, index) { final doc = filteredList[index]; String initials = _getInitials(doc.name); return GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc))), child: Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))]), child: Row(children: [Container(width: 70, height: 70, decoration: const BoxDecoration(color: Color(0xFFE0F7FA), shape: BoxShape.circle), alignment: Alignment.center, child: Text(initials, style: const TextStyle(color: Color(0xFF009688), fontWeight: FontWeight.bold, fontSize: 24))), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(doc.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 6), Text("${doc.specialty} - ${doc.hospital}", style: TextStyle(color: Colors.grey.shade600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis), const SizedBox(height: 10), Row(children: [const Icon(Icons.star_rounded, color: Colors.amber, size: 20), Text(" ${doc.rating}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), const SizedBox(width: 16), const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 18), const SizedBox(width: 4), const Text("Available Today", style: TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.w600, fontSize: 12))])]))]))); }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}