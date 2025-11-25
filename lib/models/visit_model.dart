import 'package:cloud_firestore/cloud_firestore.dart';

class VisitModel {
  final String id;
  final String userId;
  final String specialist;
  final DateTime date;
  final String diagnosis;

  VisitModel({
    required this.id,
    required this.userId,
    required this.specialist,
    required this.date,
    required this.diagnosis,
  });

  factory VisitModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VisitModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      specialist: data['specialist'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      diagnosis: data['diagnosis'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'specialist': specialist,
      'date': Timestamp.fromDate(date),
      'diagnosis': diagnosis,
    };
  }
}