import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/visit.dart';

class VisitService {
  final CollectionReference _visitsRef =
  FirebaseFirestore.instance.collection('visits');

  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  Future<void> addVisit(Visit visit) async {
    await _visitsRef.add(visit.toFirestore());
  }

  Stream<List<Visit>> watchMyVisits() {
    final userId = _currentUserId;
    if (userId == null) {
      return Stream.value([]);
    }

    return _visitsRef
        .where('userId', isEqualTo: userId)
        .orderBy('visitDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Visit.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Future<void> deleteVisit(String visitId) async {
    await _visitsRef.doc(visitId).delete();
  }

  // Lee todas las visitas del usuario actual una sola vez (para estadísticas)
  Future<List<Visit>> getMyVisitsOnce() async {
    final userId = _currentUserId;
    if (userId == null) return [];

    final snapshot = await _visitsRef.where('userId', isEqualTo: userId).get();
    return snapshot.docs.map((doc) {
      return Visit.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }
}