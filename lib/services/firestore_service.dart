import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/visit_model.dart';

class FirestoreService {
  final CollectionReference _visitsCollection =
  FirebaseFirestore.instance.collection('visits');

  User? get currentUser => FirebaseAuth.instance.currentUser;

  Stream<List<VisitModel>> getVisits() {
    if (currentUser == null) return const Stream.empty();

    return _visitsCollection
        .where('userId', isEqualTo: currentUser!.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => VisitModel.fromSnapshot(doc)).toList();
    });
  }

  Future<void> addVisit({
    required String specialist,
    required DateTime date,
    required String diagnosis,
  }) async {
    if (currentUser == null) return;

    await _visitsCollection.add({
      'userId': currentUser!.uid,
      'specialist': specialist,
      'date': Timestamp.fromDate(date),
      'diagnosis': diagnosis,
    });
  }

  Future<void> updateVisit({
    required String id,
    required String specialist,
    required DateTime date,
    required String diagnosis,
  }) async {
    await _visitsCollection.doc(id).update({
      'specialist': specialist,
      'date': Timestamp.fromDate(date),
      'diagnosis': diagnosis,
    });
  }
  Future<void> deleteVisit(String id) async {
    await _visitsCollection.doc(id).delete();
  }
}
