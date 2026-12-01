import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clint_feddback.dart';

class FeedbackRepository {
  final _col = FirebaseFirestore.instance.collection('feedbacks');

  Stream<List<ClientFeedback>> watch() => _col
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(ClientFeedback.fromDoc).toList());

  Future<void> add({
    required String name,
    required String role,
    required String message,
    required int rating,
  }) =>
      _col.add({
        'name': name,
        'role': role,
        'message': message,
        'rating': rating,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> delete(String id) => _col.doc(id).delete();
}