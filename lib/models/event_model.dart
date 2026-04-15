import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  String? id;
  String title;
  String description;
  String imageUrl;
  String mode; 
  String? location;
  String? meetingLink;
  DateTime eventDate;
  DateTime registrationStart;
  DateTime registrationEnd;
  int maxParticipants;
  int registeredCount;
  String createdBy;
  String createdByUid;
  DateTime createdAt;
  
  // New Rating Fields
  double averageRating;
  int totalRatings;

  EventModel({
    this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.mode,
    this.location,
    this.meetingLink,
    required this.eventDate,
    required this.registrationStart,
    required this.registrationEnd,
    required this.maxParticipants,
    this.registeredCount = 0,
    required this.createdBy,
    required this.createdByUid,
    required this.createdAt,
    this.averageRating = 0.0,
    this.totalRatings = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'mode': mode,
      'location': location,
      'meetingLink': meetingLink,
      'eventDate': eventDate,
      'registrationStart': registrationStart,
      'registrationEnd': registrationEnd,
      'maxParticipants': maxParticipants,
      'registeredCount': registeredCount,
      'createdBy': createdBy,
      'createdByUid': createdByUid,
      'createdAt': createdAt,
      'averageRating': averageRating,
      'totalRatings': totalRatings,
    };
  }

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      mode: data['mode'] ?? 'offline',
      location: data['location'],
      meetingLink: data['meetingLink'],
      eventDate: (data['eventDate'] as Timestamp).toDate(),
      registrationStart: (data['registrationStart'] as Timestamp).toDate(),
      registrationEnd: (data['registrationEnd'] as Timestamp).toDate(),
      maxParticipants: data['maxParticipants'] ?? 0,
      registeredCount: data['registeredCount'] ?? 0,
      createdBy: data['createdBy'] ?? '',
      createdByUid: data['createdByUid'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      totalRatings: data['totalRatings'] ?? 0,
    );
  }
}
