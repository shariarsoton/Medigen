import 'package:flutter/material.dart';
import 'package:medigen/models.dart';
import 'package:medigen/services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Add intl package to pubspec if not present, or format manually

class AppointmentsScreen extends StatelessWidget {
  final bool isHistory;
  const AppointmentsScreen({super.key, required this.isHistory});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final DatabaseService db = DatabaseService();

    if (user == null) return const Scaffold(body: Center(child: Text("Please log in")));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(isHistory ? "Medical History" : "My Appointments"),
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: db.getUserAppointments(user.uid, isHistory: isHistory),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final apps = snapshot.data ?? [];

          if (apps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isHistory ? Icons.history : Icons.calendar_today, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(isHistory ? "No past appointments" : "No upcoming appointments", style: const TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
                  border: isHistory ? null : Border.all(color: const Color(0xFF00BCD4).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isHistory ? Colors.grey.shade100 : const Color(0xFFE0F7FA),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        isHistory ? Icons.check_circle_outline : Icons.access_time_filled,
                        color: isHistory ? Colors.grey : const Color(0xFF00BCD4),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(app.doctorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(app.doctorSpecialty, style: const TextStyle(color: Color(0xFF00BCD4), fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(app.hospital, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.calendar_month_rounded, size: 14, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              // Simple date formatting
                              Text(
                                "${app.dateTime.day}/${app.dateTime.month}/${app.dateTime.year} • ${app.dateTime.hour}:${app.dateTime.minute.toString().padLeft(2,'0')}",
                                style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}