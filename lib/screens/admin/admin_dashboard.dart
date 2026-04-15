import 'package:eventsapp/models/event_model.dart';
import 'package:eventsapp/screens/admin/approve_sub_admins_screen.dart';
import 'package:eventsapp/screens/admin/create_event_screen.dart';
import 'package:eventsapp/screens/event_view_screen.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../welcome/welcome.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  // Dummy Base64 Image String (A small placeholder)
  final String dummyImage = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";

  Future<void> _addSampleData(BuildContext context) async {
    final fs = FirestoreService();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // List of Dummy Events
    List<EventModel> samples = [
      EventModel(
        title: "Tech Hackathon 2024",
        description: "A 24-hour coding challenge for developers.",
        imageUrl: dummyImage,
        mode: "offline",
        location: "Block A, Seminar Hall",
        eventDate: DateTime.now().add(const Duration(days: 10)),
        registrationStart: DateTime.now(),
        registrationEnd: DateTime.now().add(const Duration(days: 5)),
        maxParticipants: 100,
        createdBy: "Admin",
        createdByUid: user.uid,
        createdAt: DateTime.now(),
      ),
      EventModel(
        title: "Flutter Workshop",
        description: "Learn how to build apps with Flutter and Firebase.",
        imageUrl: dummyImage,
        mode: "online",
        meetingLink: "https://meet.google.com/abc-defg-hij",
        eventDate: DateTime.now().add(const Duration(days: 15)),
        registrationStart: DateTime.now(),
        registrationEnd: DateTime.now().add(const Duration(days: 10)),
        maxParticipants: 50,
        createdBy: "Admin",
        createdByUid: user.uid,
        createdAt: DateTime.now(),
      ),
      EventModel(
        title: "Annual Sports Meet",
        description: "Join the biggest sports event of the year!",
        imageUrl: dummyImage,
        mode: "offline",
        location: "College Ground",
        eventDate: DateTime.now().add(const Duration(days: 30)),
        registrationStart: DateTime.now(),
        registrationEnd: DateTime.now().add(const Duration(days: 20)),
        maxParticipants: 200,
        createdBy: "Admin",
        createdByUid: user.uid,
        createdAt: DateTime.now(),
      ),
    ];

    try {
      for (var event in samples) {
        await fs.createEvent(event);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sample Data Added Successfully! 🎉")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding sample data: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: const Color(0xff4e73df),
        actions: [
          IconButton(
            onPressed: () => _addSampleData(context),
            icon: const Icon(Icons.add_task), // Button to add dummy data
            tooltip: "Add Sample Data",
          ),
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const Welcome()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              "Welcome, Admin!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            _dashboardButton(
              context,
              "Approve Sub-Admins",
              Icons.person_add,
              const Color(0xff4e73df),
              const ApproveSubAdminsScreen(),
            ),
            const SizedBox(height: 15),
            _dashboardButton(
              context,
              "Create New Event",
              Icons.event_note,
              const Color(0xff1cc88a),
              const CreateEventScreen(),
            ),
            const SizedBox(height: 15),
            _dashboardButton(
              context,
              "View All Events",
              Icons.visibility,
              const Color(0xff36b9cc),
              const EventViewScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardButton(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen));
        },
        icon: Icon(icon, color: Colors.white),
        label: Text(title, style: const TextStyle(fontSize: 18, color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}
