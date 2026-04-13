import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medigen/models.dart';

class DatabaseService {
  final CollectionReference donorCollection = FirebaseFirestore.instance.collection('donors');
  final CollectionReference appointmentCollection = FirebaseFirestore.instance.collection('appointments');
  final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
  final CollectionReference postCollection = FirebaseFirestore.instance.collection('posts'); // New

  // --- USER PROFILE ---
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    await userCollection.doc(uid).set(data, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>> getUserData(String uid) {
    return userCollection.doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return snapshot.data() as Map<String, dynamic>;
      }
      return {};
    });
  }

  // --- BLOOD BANK ---
  Future<void> addDonor(Donor donor) async {
    await donorCollection.add(donor.toMap());
  }

  Stream<List<Donor>> getDonors(String bloodGroup) {
    Query query = donorCollection;
    if (bloodGroup != "All") {
      query = query.where('bloodGroup', isEqualTo: bloodGroup);
    }
    return query.snapshots().map((snapshot) {
      List<Donor> donors = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Donor.fromMap(doc.id, data);
      }).toList();
      donors.sort((a, b) {
        if (a.timestamp == null || b.timestamp == null) return 0;
        return b.timestamp!.compareTo(a.timestamp!);
      });
      return donors;
    });
  }

  // --- APPOINTMENTS ---
  Future<void> addAppointment(Appointment appointment) async {
    await appointmentCollection.add(appointment.toMap());
  }

  Stream<List<Appointment>> getUserAppointments(String userId, {required bool isHistory}) {
    return appointmentCollection.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      List<Appointment> apps = snapshot.docs.map((doc) {
        return Appointment.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
      final now = DateTime.now();
      if (isHistory) {
        apps = apps.where((a) => a.dateTime.isBefore(now) || a.status == 'completed').toList();
      } else {
        apps = apps.where((a) => a.dateTime.isAfter(now) && a.status == 'upcoming').toList();
      }
      apps.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return apps;
    });
  }

  // --- COMMUNITY POSTS (NEW) ---
  Future<void> addPost(Post post) async {
    await postCollection.add(post.toMap());
  }

  Stream<List<Post>> getPosts() {
    return postCollection.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Post.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}