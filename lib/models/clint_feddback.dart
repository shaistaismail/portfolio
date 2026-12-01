import 'package:cloud_firestore/cloud_firestore.dart';

/// Client ka diya hua feedback (collection: feedbacks)
class ClientFeedback {
  final String id;
  final String name;
  final String role; // optional: "CEO, XYZ" / "Client"
  final String message;
  final int rating; // 1..5
  final DateTime? createdAt;

  const ClientFeedback({
    required this.id,
    required this.name,
    required this.role,
    required this.message,
    required this.rating,
    this.createdAt,
  });

  factory ClientFeedback.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final r = m['rating'];
    return ClientFeedback(
      id: d.id,
      name: (m['name'] ?? '').toString(),
      role: (m['role'] ?? '').toString(),
      message: (m['message'] ?? '').toString(),
      rating: r is num ? r.toInt().clamp(1, 5) : 5,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}