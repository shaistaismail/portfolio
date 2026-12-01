import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/portfolio_data.dart';

/// Whole portfolio lives in ONE document: portfolio/main
class PortfolioRepository {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _doc => _db.collection('portfolio').doc('main');

  Stream<PortfolioData?> watch() => _doc.snapshots().map((s) {
    final d = s.data();
    return d == null ? null : PortfolioData.fromMap(d);
  });

  Future<void> save(PortfolioData data) => _doc.set(data.toMap());

  Future<void> sendMessage({required String name, required String email, required String message}) =>
      _db.collection('messages').add({
        'name': name,
        'email': email,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
      });
}