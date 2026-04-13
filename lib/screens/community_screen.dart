import 'package:flutter/material.dart';
import 'package:medigen/models.dart';
import 'package:medigen/services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final DatabaseService _db = DatabaseService();

  void _showPostOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("What do you want to post?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.star_rate_rounded, color: Color(0xFF00BCD4))),
              title: const Text("Doctor Review", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text("Rate your experience with a specialist"),
              onTap: () { Navigator.pop(context); _openAddReviewModal(); },
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.forum_rounded, color: Colors.orange.shade700)),
              title: const Text("Start Discussion", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text("Ask questions or share health tips"),
              onTap: () { Navigator.pop(context); _openAddDiscussionModal(); },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _openAddReviewModal() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (context) => const AddReviewModal());
  }

  void _openAddDiscussionModal() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (context) => const AddDiscussionModal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text("Community"), centerTitle: true, elevation: 0, backgroundColor: const Color(0xFFF8F9FA)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showPostOptions,
        backgroundColor: const Color(0xFF00BCD4),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("New Post", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<List<Post>>(
        stream: _db.getPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error loading posts"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final posts = snapshot.data ?? [];

          if (posts.isEmpty) return const Center(child: Text("No posts yet. Be the first!"));

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final isReview = post.doctorName != null;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isReview ? const Color(0xFFE0F7FA) : Colors.orange.shade50,
                          radius: 20,
                          child: Text(post.username.isNotEmpty ? post.username[0] : 'U', style: TextStyle(color: isReview ? const Color(0xFF00BCD4) : Colors.orange.shade700, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(post.username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(post.timeAgo, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const Spacer(),
                        if (isReview)
                          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.star_rounded, color: Colors.amber, size: 16), Text(" ${post.rating}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF006064)))]))
                        else
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)), child: Text("Discussion", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.orange.shade800)))
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Title
                    if (!isReview && post.title != null) Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Text(post.title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87))),
                    // Doctor Name
                    if (isReview && post.doctorName != null) Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Row(children: [const Text("Reviewed: ", style: TextStyle(color: Colors.grey, fontSize: 13)), Text(post.doctorName!, style: const TextStyle(color: Color(0xFF00BCD4), fontWeight: FontWeight.bold, fontSize: 14))])),
                    // Content
                    Text(post.content, style: TextStyle(fontSize: 15, height: 1.4, color: Colors.grey.shade800)),
                    const SizedBox(height: 16),
                    // Footer
                    Row(children: [Icon(Icons.favorite_border_rounded, size: 20, color: Colors.grey.shade400), const SizedBox(width: 6), Text("${post.likes}", style: TextStyle(color: Colors.grey.shade600, fontSize: 13)), const SizedBox(width: 20), Icon(Icons.chat_bubble_outline_rounded, size: 20, color: Colors.grey.shade400), const SizedBox(width: 6), Text("Reply", style: TextStyle(color: Colors.grey.shade600, fontSize: 13))])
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

// --- Add Review Modal ---
class AddReviewModal extends StatefulWidget { const AddReviewModal({super.key}); @override State<AddReviewModal> createState() => _AddReviewModalState(); }
class _AddReviewModalState extends State<AddReviewModal> {
  String? _selectedDoctor;
  double _rating = 5.0;
  final TextEditingController _reviewController = TextEditingController();
  final DatabaseService _db = DatabaseService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Write a Review", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text("Select Doctor", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: _selectedDoctor, hint: const Text("Choose a doctor..."), isExpanded: true, items: doctors.map((doc) => DropdownMenuItem(value: doc.name, child: Text(doc.name))).toList(), onChanged: (val) => setState(() => _selectedDoctor = val))),
          ),
          const SizedBox(height: 24),
          const Text("Your Rating", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(children: List.generate(5, (index) => IconButton(onPressed: () => setState(() => _rating = index + 1.0), icon: Icon(index < _rating ? Icons.star_rounded : Icons.star_border_rounded, color: Colors.amber, size: 32)))),
          const SizedBox(height: 24),
          TextField(controller: _reviewController, maxLines: 5, decoration: InputDecoration(hintText: "Share your experience...", filled: true, fillColor: const Color(0xFFF8F9FA), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none), contentPadding: const EdgeInsets.all(16))),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () async {
                if (_selectedDoctor != null && _reviewController.text.isNotEmpty) {
                  setState(() => _isLoading = true);
                  final user = _auth.currentUser;
                  final username = user?.displayName ?? user?.email?.split('@')[0] ?? "Anonymous";

                  await _db.addPost(Post(
                      id: '',
                      username: username,
                      content: _reviewController.text,
                      timestamp: DateTime.now(),
                      doctorName: _selectedDoctor,
                      rating: _rating
                  ));

                  if (mounted) Navigator.pop(context, true);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BCD4), padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)) : const Text("Submit Review", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }
}

// --- Add Discussion Modal ---
class AddDiscussionModal extends StatefulWidget { const AddDiscussionModal({super.key}); @override State<AddDiscussionModal> createState() => _AddDiscussionModalState(); }
class _AddDiscussionModalState extends State<AddDiscussionModal> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final DatabaseService _db = DatabaseService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Start a Discussion", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(controller: _titleController, decoration: InputDecoration(hintText: "Topic Title (e.g. Diet)", filled: true, fillColor: const Color(0xFFF8F9FA), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
          const SizedBox(height: 12),
          TextField(controller: _contentController, maxLines: 6, decoration: InputDecoration(hintText: "What's on your mind?", filled: true, fillColor: const Color(0xFFF8F9FA), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () async {
                if (_titleController.text.isNotEmpty && _contentController.text.isNotEmpty) {
                  setState(() => _isLoading = true);
                  final user = _auth.currentUser;
                  final username = user?.displayName ?? user?.email?.split('@')[0] ?? "Anonymous";

                  await _db.addPost(Post(
                      id: '',
                      username: username,
                      content: _contentController.text,
                      timestamp: DateTime.now(),
                      title: _titleController.text
                  ));

                  if (mounted) Navigator.pop(context, true);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)) : const Text("Post Discussion", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }
}