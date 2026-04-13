import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Doctor {
  final String name;
  final String specialty;
  final String hospital;
  final double rating;
  final String imageUrl;
  final String about;
  final String experience;
  final String patientCount;
  final String distance;

  Doctor(this.name, this.specialty, this.hospital, this.rating, this.imageUrl, this.about, this.experience, this.patientCount, this.distance);
}

class Hospital {
  final String name;
  final String address;
  final String phone;
  final String imageUrl;
  final double rating;
  final String distance;

  Hospital(this.name, this.address, this.phone, this.imageUrl, this.rating, this.distance);
}

// --- UPDATED POST MODEL FOR FIREBASE ---
class Post {
  final String id;
  final String username;
  final String content;
  final DateTime timestamp;
  final int likes;
  final String? doctorName;
  final double? rating;
  final String? title;

  Post({
    required this.id,
    required this.username,
    required this.content,
    required this.timestamp,
    this.likes = 0,
    this.doctorName,
    this.rating,
    this.title
  });

  // Calculate "2h ago" etc.
  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inDays > 0) return "${diff.inDays}d ago";
    if (diff.inHours > 0) return "${diff.inHours}h ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m ago";
    return "Just now";
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'content': content,
      'createdAt': FieldValue.serverTimestamp(), // Use server time
      'likes': likes,
      'doctorName': doctorName,
      'rating': rating,
      'title': title,
    };
  }

  factory Post.fromMap(String id, Map<String, dynamic> map) {
    DateTime created = DateTime.now();
    if (map['createdAt'] != null) {
      created = (map['createdAt'] as Timestamp).toDate();
    }
    return Post(
      id: id,
      username: map['username'] ?? 'Anonymous',
      content: map['content'] ?? '',
      timestamp: created,
      likes: map['likes'] ?? 0,
      doctorName: map['doctorName'],
      rating: (map['rating'] as num?)?.toDouble(),
      title: map['title'],
    );
  }
}

class Donor {
  final String id;
  final String name;
  final String bloodGroup;
  final String phone;
  final String location;
  final DateTime? timestamp;

  Donor({required this.id, required this.name, required this.bloodGroup, required this.phone, required this.location, this.timestamp});

  Map<String, dynamic> toMap() {
    return {
      'name': name, 'bloodGroup': bloodGroup, 'phone': phone, 'location': location, 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory Donor.fromMap(String id, Map<String, dynamic> map) {
    DateTime? created;
    if (map['createdAt'] != null) created = (map['createdAt'] as Timestamp).toDate();
    return Donor(id: id, name: map['name'] ?? '', bloodGroup: map['bloodGroup'] ?? '', phone: map['phone'] ?? '', location: map['location'] ?? '', timestamp: created);
  }
}

class Appointment {
  final String id;
  final String userId;
  final String doctorName;
  final String doctorSpecialty;
  final String hospital;
  final DateTime dateTime;
  final String status;

  Appointment({required this.id, required this.userId, required this.doctorName, required this.doctorSpecialty, required this.hospital, required this.dateTime, required this.status});

  Map<String, dynamic> toMap() {
    return {
      'userId': userId, 'doctorName': doctorName, 'doctorSpecialty': doctorSpecialty, 'hospital': hospital, 'dateTime': Timestamp.fromDate(dateTime), 'status': status,
    };
  }

  factory Appointment.fromMap(String id, Map<String, dynamic> map) {
    return Appointment(id: id, userId: map['userId'] ?? '', doctorName: map['doctorName'] ?? '', doctorSpecialty: map['doctorSpecialty'] ?? '', hospital: map['hospital'] ?? '', dateTime: (map['dateTime'] as Timestamp).toDate(), status: map['status'] ?? 'upcoming');
  }
}

// --- Mock Data ---
const String h1 = "MediGen Central Hospital";
const String h2 = "Sunrise Health Clinic";
const String h3 = "City Care Hospital";
const String h4 = "Green Valley Clinic";
const String h5 = "Westside Medical Center";

final List<Doctor> doctors = [
  Doctor("Dr. Sarah Jenkins", "Cardiologist", h1, 4.9, "https://i.pravatar.cc/150?img=5", "Expert in heart health.", "12 Yrs", "1.5k+", "2.5 km"),
  Doctor("Dr. Mike Ross", "Neurologist", h1, 4.8, "https://i.pravatar.cc/150?img=11", "Specialist in brain disorders.", "8 Yrs", "800+", "1.2 km"),
  Doctor("Dr. Alan Grant", "Surgeon", h1, 4.5, "https://i.pravatar.cc/150?img=52", "General Surgeon.", "15 Yrs", "2k+", "2.5 km"),
  Doctor("Dr. Emily Blunt", "Pediatrician", h2, 4.7, "https://i.pravatar.cc/150?img=9", "Great with kids.", "5 Yrs", "2k+", "3.0 km"),
  Doctor("Dr. Linda Kim", "Ophthalmologist", h2, 4.6, "https://i.pravatar.cc/150?img=24", "Vision expert.", "9 Yrs", "1k+", "3.0 km"),
  Doctor("Dr. John Doe", "Dermatologist", h3, 4.5, "https://i.pravatar.cc/150?img=3", "Skin specialist.", "10 Yrs", "1.2k+", "5.0 km"),
  Doctor("Dr. Raj Patel", "Orthopedic", h3, 4.7, "https://i.pravatar.cc/150?img=60", "Bone specialist.", "14 Yrs", "1.8k+", "5.0 km"),
  Doctor("Dr. James Wilson", "Oncologist", h5, 4.9, "https://i.pravatar.cc/150?img=13", "Cancer specialist.", "15 Yrs", "900+", "4.2 km"),
  Doctor("Dr. Susan Connor", "Dentist", h4, 4.8, "https://i.pravatar.cc/150?img=44", "Dental care.", "7 Yrs", "1.1k+", "6.0 km"),
];

final List<Hospital> hospitals = [
  Hospital(h1, "123 Wellness Ave, NY", "+1 555-0123", "https://images.unsplash.com/photo-1587351021759-3e566b9c48fd?auto=format&fit=crop&w=400&q=80", 4.8, "2.5 km"),
  Hospital(h2, "456 Sunshine Blvd, CA", "+1 555-0199", "https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?auto=format&fit=crop&w=400&q=80", 4.6, "3.0 km"),
  Hospital(h3, "789 Metro St, NY", "+1 555-0888", "https://images.unsplash.com/photo-1512678080530-7760d81faba6?auto=format&fit=crop&w=400&q=80", 4.5, "5.0 km"),
  Hospital(h4, "101 Nature Rd, TX", "+1 555-0456", "https://images.unsplash.com/photo-1505751172876-fa1923c5c528?auto=format&fit=crop&w=400&q=80", 4.7, "6.0 km"),
  Hospital(h5, "55 West St, CA", "+1 555-0999", "https://images.unsplash.com/photo-1516549655169-df83a092fc51?auto=format&fit=crop&w=400&q=80", 4.9, "4.2 km"),
];

// Replaced mock posts with empty list as we now use Firebase
List<Post> communityPosts = [];