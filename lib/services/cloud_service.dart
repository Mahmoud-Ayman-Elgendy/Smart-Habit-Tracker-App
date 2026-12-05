import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit.dart';

/// Firestore structure:  users/{uid}/habits/{habitId}
class CloudService {
  FirebaseFirestore get _fs => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _fs.collection('users').doc(uid).collection('habits');

  Future<List<Habit>> fetch(String uid) async {
    final snap = await _col(uid).get().timeout(const Duration(seconds: 10));
    return snap.docs.map((d) => Habit.fromCloud(d.id, d.data())).toList();
  }

  Future<void> upsert(String uid, Habit habit) =>
      _col(uid).doc(habit.id).set(habit.toCloud());

  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}
