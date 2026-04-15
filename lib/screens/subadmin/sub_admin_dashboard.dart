import 'package:eventsapp/screens/admin/create_event_screen.dart';
import 'package:eventsapp/screens/event_view_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../welcome/welcome.dart';

class SubAdminDashboard extends StatelessWidget {
  const SubAdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sub-Admin Dashboard"),
        backgroundColor: const Color(0xff4e73df),
        actions: [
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
              "Welcome, Sub-Admin!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            _dashboardButton(
              context,
              "Create New Event",
              Icons.event_available,
              const Color(0xff1cc88a),
              const CreateEventScreen(),
            ),
            const SizedBox(height: 15),
            _dashboardButton(
              context,
              "View Events",
              Icons.list_alt,
              const Color(0xff4e73df),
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
