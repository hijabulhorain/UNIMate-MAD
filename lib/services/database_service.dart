import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _subjects {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('User not logged in.');
    return _firestore.collection('users').doc(uid).collection('subjects');
  }
  Stream<QuerySnapshot<Map<String, dynamic>>> getSubjects() =>
      _subjects.snapshots();

  Future<void> addSubject(Map<String, dynamic> data) => _subjects.add(data);
  Future<void> updateSubject(String id, Map<String, dynamic> data) =>
      _subjects.doc(id).update(data);

  Future<void> deleteSubject(String id) => _subjects.doc(id).delete();
}