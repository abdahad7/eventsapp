import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // User methods
  Future<void> addUser(Map<String, dynamic> user, String uid) {
    return _db.collection('users').doc(uid).set(user);
  }

  Future<DocumentSnapshot> getUser(String uid) {
    return _db.collection('users').doc(uid).get();
  }

  Stream<QuerySnapshot> getPendingSubAdmins() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'sub_admin')
        .where('approved', isEqualTo: false)
        .snapshots();
  }

  Future<void> approveSubAdmin(String uid) {
    return _db.collection('users').doc(uid).update({'approved': true});
  }

  // Event methods
  Future<String> uploadEventImage(File image) async {
    try {
      List<int> imageBytes = await image.readAsBytes();
      return base64Encode(imageBytes);
    } catch (e) {
      throw Exception("Failed to process image: $e");
    }
  }

  Future<void> createEvent(EventModel event) {
    return _db.collection('events').add(event.toMap());
  }

  Future<void> updateEvent(EventModel event) {
    return _db.collection('events').doc(event.id).update(event.toMap());
  }

  Stream<List<EventModel>> getEvents() {
    return _db.collection('events').orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> deleteEvent(String eventId, String imageUrl) async {
    await _db.collection('events').doc(eventId).delete();
  }

  Future<void> registerForEvent({
    required EventModel event,
    required String userId,
    required String userName,
    required String userEmail,
    required String rollNo,
    required String department,
    required String course,
    required String semester,
  }) async {
    DocumentReference eventRef = _db.collection('events').doc(event.id);
    DocumentReference regRef = eventRef.collection('registrations').doc(userId);
    DocumentReference userRegRef = _db.collection('user_registrations').doc("${userId}_${event.id}");

    return _db.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(eventRef);
      if (!snapshot.exists) throw Exception("Event does not exist!");

      int currentCount = (snapshot.data() as Map<String, dynamic>)['registeredCount'] ?? 0;
      int maxParticipants = (snapshot.data() as Map<String, dynamic>)['maxParticipants'] ?? 0;

      if (currentCount >= maxParticipants) throw Exception("Event is full!");

      transaction.update(eventRef, {'registeredCount': FieldValue.increment(1)});
      
      transaction.set(regRef, {
        'userId': userId,
        'studentName': userName,
        'studentEmail': userEmail,
        'rollNo': rollNo,
        'department': department,
        'course': course,
        'semester': semester,
        'registeredAt': FieldValue.serverTimestamp(),
        'attended': false,
        'disqualified': false,
      });

      transaction.set(userRegRef, {
        'userId': userId,
        'eventId': event.id,
        'eventTitle': event.title,
        'eventDate': event.eventDate,
        'imageUrl': event.imageUrl,
        'registeredAt': FieldValue.serverTimestamp(),
        'disqualified': false, // Ensure this field exists
      });
    });
  }

  // Disqualify logic updated to update BOTH locations
  Future<void> disqualifyStudent(String eventId, String userId, String reason) async {
    final eventRef = _db.collection('events').doc(eventId);
    final regRef = eventRef.collection('registrations').doc(userId);
    final userRegRef = _db.collection('user_registrations').doc("${userId}_$eventId");

    return _db.runTransaction((transaction) async {
      final eventSnap = await transaction.get(eventRef);
      final regSnap = await transaction.get(regRef);

      if (!eventSnap.exists || !regSnap.exists) return;

      bool alreadyDisqualified = regSnap.get('disqualified') ?? false;

      if (!alreadyDisqualified) {
        // Decrease count
        transaction.update(eventRef, {
          'registeredCount': FieldValue.increment(-1),
        });
      }

      // Update in Event Subcollection
      transaction.update(regRef, {
        'disqualified': true,
        'disqualificationReason': reason,
      });

      // Update in User Global List (User Dashboard/Profile)
      transaction.update(userRegRef, {
        'disqualified': true,
        'disqualificationReason': reason,
      });
    });
  }

  Future<bool> isUserRegistered(String eventId, String userId) async {
    DocumentSnapshot doc = await _db.collection('events').doc(eventId).collection('registrations').doc(userId).get();
    return doc.exists;
  }

  Future<void> submitReview(String eventId, String userId, double rating, String review) async {
    DocumentReference eventRef = _db.collection('events').doc(eventId);
    DocumentReference regRef = eventRef.collection('registrations').doc(userId);

    return _db.runTransaction((transaction) async {
      DocumentSnapshot eventSnap = await transaction.get(eventRef);
      DocumentSnapshot regSnap = await transaction.get(regRef);

      if (regSnap.get('rating') != null) throw Exception("Already reviewed!");

      double oldAvg = (eventSnap.get('averageRating') ?? 0.0).toDouble();
      int total = eventSnap.get('totalRatings') ?? 0;

      double newAvg = ((oldAvg * total) + rating) / (total + 1);

      transaction.update(eventRef, {
        'averageRating': newAvg,
        'totalRatings': total + 1,
      });

      transaction.update(regRef, {
        'rating': rating,
        'review': review,
      });
    });
  }

  Future<Map<String, int>> getStudentStats(String userId) async {
    DateTime now = DateTime.now();
    QuerySnapshot regs = await _db.collection('user_registrations')
        .where('userId', isEqualTo: userId).get();

    int upcoming = 0;
    int completed = 0;

    for (var doc in regs.docs) {
      DateTime eventDate = (doc.get('eventDate') as Timestamp).toDate();
      if (eventDate.isAfter(now)) upcoming++;
      else completed++;
    }

    return {'total': regs.docs.length, 'upcoming': upcoming, 'completed': completed};
  }
}
