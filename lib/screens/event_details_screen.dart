import 'dart:convert';
import 'package:eventsapp/models/event_model.dart';
import 'package:eventsapp/screens/admin/create_event_screen.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventDetailsScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailsScreen({super.key, required this.event});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  bool _isRegistered = false;
  bool _loading = true;
  String _userRole = 'user';
  String _userName = '';
  String _rollNo = '';
  String _dept = '';
  String _course = '';
  String _sem = '';
  bool _isDisqualified = false;
  String _disqualifyReason = '';

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        final results = await Future.wait([
          _firestoreService.isUserRegistered(widget.event.id!, user.uid),
          _firestoreService.getUser(user.uid),
          FirebaseFirestore.instance.collection('events').doc(widget.event.id).collection('registrations').doc(user.uid).get(),
        ]);

        final eventDoc = await FirebaseFirestore.instance
            .collection('events')
            .doc(widget.event.id)
            .get();

        if (mounted) {
          setState(() {
            if (eventDoc.exists) {
              widget.event.registeredCount = eventDoc.get('registeredCount') ?? 0;
            }

            _isRegistered = results[0] as bool;

            DocumentSnapshot userDoc = results[1] as DocumentSnapshot;
            if (userDoc.exists) {
              _userRole = userDoc.get('role') ?? 'user';
              _userName = userDoc.get('name') ?? 'Student';
              _rollNo = userDoc.get('rollNo') ?? 'N/A';
              _dept = userDoc.get('department') ?? 'N/A';
              _course = userDoc.get('course') ?? 'N/A';
              _sem = userDoc.get('semester') ?? 'N/A';
            }

            DocumentSnapshot regDoc = results[2] as DocumentSnapshot;
            if (regDoc.exists) {
              _isDisqualified = regDoc.get('disqualified') ?? false;
              _disqualifyReason = regDoc.get('disqualificationReason') ?? 'No reason provided';
            }

            _loading = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _loading = false);
        print("Error: $e");
      }
    }
  }

  Future<void> _register() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _loading = true);

    try {
      await _firestoreService.registerForEvent(
        event: widget.event,
        userId: user.uid,
        userName: _userName,
        userEmail: user.email!,
        rollNo: _rollNo,
        department: _dept,
        course: _course,
        semester: _sem,
      );

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registered Successfully! ✅")));

      await _loadInitialData(); 
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showDisqualifyDialog(String studentUid, String studentName) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Disqualify $studentName"),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
              hintText: "Reason for disqualification"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              String reason = reasonController.text.trim();

              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Enter reason")));
                return;
              }

              Navigator.pop(context);
              setState(() => _loading = true);

              try {
                await _firestoreService.disqualifyStudent(
                    widget.event.id!, studentUid, reason);

                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Disqualified 🚫")));

                await _loadInitialData();
              } catch (e) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text("$e")));
              } finally {
                if (mounted) setState(() => _loading = false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Disqualify",
                style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final now = DateTime.now();
    bool isCompleted = now.isAfter(event.eventDate.add(const Duration(days: 1)));
    bool isToday = DateFormat('yyyy-MM-dd').format(now) == DateFormat('yyyy-MM-dd').format(event.eventDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        backgroundColor: const Color(0xff4e73df),
        actions: [
          if (_userRole == 'admin') ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CreateEventScreen(eventToEdit: event))),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                bool confirm = await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                        title: const Text("Delete Event?"),
                        content: const Text("Are you sure you want to delete this event? This cannot be undone."),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red)))
                        ]));
                if (confirm) {
                  setState(() => _loading = true);
                  await _firestoreService.deleteEvent(widget.event.id!, widget.event.imageUrl);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Event Deleted!")));
                }
              },
            ),
          ]
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildImage(event.imageUrl),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isToday) _badge("TODAY", Colors.red),
                      if (isCompleted) _badge("Completed", Colors.grey),
                      const Spacer(),
                      _badge(event.mode.toUpperCase(), event.mode == "online" ? Colors.green : Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(event.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(event.description),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xff4e73df).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Capacity Status:", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          "${event.registeredCount} / ${event.maxParticipants}",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: event.registeredCount >= event.maxParticipants ? Colors.red : const Color(0xff4e73df),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  if (_userRole == 'user') ...[
                    if (_isDisqualified)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.error_outline, color: Colors.red),
                                SizedBox(width: 10),
                                Text("DISQUALIFIED", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text("Reason: $_disqualifyReason", style: const TextStyle(color: Colors.black87)),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isRegistered ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff4e73df),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            _isRegistered ? "Already Registered" : "Register Now",
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                  ],

                  if (_userRole != 'user') ...[
                    const Divider(height: 40),
                    const Text("Registered Students",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff4e73df))),
                    const SizedBox(height: 10),
                    _buildRegisteredUsersList(event.id!)
                  ]
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRegisteredUsersList(String eventId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .doc(eventId)
          .collection('registrations')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) return const Text("No registrations yet.");

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
            String userId = snapshot.data!.docs[index].id;
            bool disqualified = data['disqualified'] ?? false;

            return Card(
              color: disqualified ? Colors.red[50] : Colors.white,
              child: ListTile(
                title: Text(
                  data['studentName'] ?? '',
                  style: TextStyle(
                    decoration: disqualified ? TextDecoration.lineThrough : null,
                    color: disqualified ? Colors.red : Colors.black,
                  ),
                ),
                subtitle: disqualified ? const Text("DISQUALIFIED", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)) : null,
                trailing: (disqualified || _userRole == 'user') ? null : IconButton(
                  icon: const Icon(Icons.person_remove, color: Colors.red),
                  onPressed: () => _showDisqualifyDialog(userId, data['studentName']),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildImage(String url) {
    try {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        child: url.startsWith('http')
            ? Image.network(url, height: 250, width: double.infinity, fit: BoxFit.cover)
            : Image.memory(base64Decode(url), height: 250, width: double.infinity, fit: BoxFit.cover),
      );
    } catch (e) {
      return Container(height: 250, color: Colors.grey[300], child: const Icon(Icons.image));
    }
  }
}
