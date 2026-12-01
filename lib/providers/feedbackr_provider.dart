import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/clint_feddback.dart';
import '../services/feedback_repositry.dart';



class FeedbackProvider extends ChangeNotifier {
  FeedbackProvider(this._repo) {
    _sub = _repo.watch().listen((list) {
      items = list;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (e) {
      error = e.toString();
      loading = false;
      notifyListeners();
    });
  }

  final FeedbackRepository _repo;
  late final StreamSubscription<List<ClientFeedback>> _sub;

  List<ClientFeedback> items = [];
  bool loading = true;
  bool sending = false;
  String? error;
  DateTime? _lastSent;

  double get average =>
      items.isEmpty ? 0 : items.map((e) => e.rating).reduce((a, b) => a + b) / items.length;

  /// Returns null on success, or an error message.
  Future<String?> submit({
    required String name,
    required String role,
    required String message,
    required int rating,
  }) async {
    // spam se bachao: 30 second mein sirf ek feedback
    final last = _lastSent;
    if (last != null && DateTime.now().difference(last).inSeconds < 30) {
      return 'Thodi der baad dobara bhejein.';
    }
    sending = true;
    notifyListeners();
    try {
      await _repo.add(name: name, role: role, message: message, rating: rating);
      _lastSent = DateTime.now();
      return null;
    } catch (e) {
      return 'Feedback nahi bheja ja saka: $e';
    } finally {
      sending = false;
      notifyListeners();
    }
  }

  Future<void> remove(String id) => _repo.delete(id);

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}