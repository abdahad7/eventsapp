import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:flutter/material.dart';

class ApproveSubAdminsScreen extends StatefulWidget {
  const ApproveSubAdminsScreen({super.key});

  @override
  State<ApproveSubAdminsScreen> createState() => _ApproveSubAdminsScreenState();
}

class _ApproveSubAdminsScreenState extends State<ApproveSubAdminsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Approve Sub-Admins"),
        backgroundColor: const Color(0xff4e73df),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getPendingSubAdmins(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No pending approvals.",
                style: TextStyle(fontSize: 18),
              ),
            );
          }
          return ListView(
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                elevation: 3,
                child: ListTile(
                  title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.bold),),
                  subtitle: Text(data['email']),
                  trailing: ElevatedButton(
                    onPressed: () => _firestoreService.approveSubAdmin(document.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff1cc88a),
                    ),
                    child: const Text("Approve"),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
