import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final FirestoreService _fs = FirestoreService();
  final User? _user = FirebaseAuth.instance.currentUser;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: const Color(0xff4e73df),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Stats"),
            Tab(text: "My Events"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStatsTab(),
          _buildMyEventsTab(),
        ],
      ),
    );
  }

  Widget _buildStatsTab() {
    return FutureBuilder<Map<String, int>>(
      future: _fs.getStudentStats(_user!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final stats = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
              const SizedBox(height: 10),
              Text(_user?.email ?? "", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statCard("Total", stats['total']!),
                  _statCard("Upcoming", stats['upcoming']!),
                  _statCard("Completed", stats['completed']!),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(String label, int count) {
    return Column(
      children: [
        Text(count.toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xff4e73df))),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildMyEventsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('user_registrations')
          .where('userId', isEqualTo: _user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) return const Center(child: Text("No events registered yet."));

        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            DateTime date = (data['eventDate'] as Timestamp).toDate();
            bool disqualified = data['disqualified'] ?? false;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                leading: Icon(Icons.event, color: disqualified ? Colors.red : const Color(0xff4e73df)),
                title: Text(data['eventTitle'] ?? "No Title", 
                  style: TextStyle(
                    decoration: disqualified ? TextDecoration.lineThrough : null,
                    color: disqualified ? Colors.red : Colors.black,
                  ),
                ),
                subtitle: Text(DateFormat('dd MMM yyyy').format(date)),
                trailing: disqualified 
                  ? const Text("DISQUALIFIED", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12))
                  : (date.isBefore(DateTime.now()) 
                    ? const Text("Completed", style: TextStyle(color: Colors.grey))
                    : const Text("Upcoming", style: TextStyle(color: Colors.green))),
              ),
            );
          },
        );
      },
    );
  }
}
