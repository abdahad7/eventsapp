import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationModel {
  String userId;
  String studentName;
  String studentEmail;
  DateTime registeredAt;
  bool attended;
  double? rating;
  String? review;

  RegistrationModel({
    required this.userId,
    required this.studentName,
    required this.studentEmail,
    required this.registeredAt,
    this.attended = false,
    this.rating,
    this.review,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'registeredAt': registeredAt,
      'attended': attended,
      'rating': rating,
      'review': review,
    };
  }

  factory RegistrationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RegistrationModel(
      userId: data['userId'] ?? '',
      studentName: data['studentName'] ?? '',
      studentEmail: data['studentEmail'] ?? '',
      registeredAt: (data['registeredAt'] as Timestamp).toDate(),
      attended: data['attended'] ?? false,
      rating: data['rating']?.toDouble(),
      review: data['review'],
    );
  }
}
