import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/contsatnt.dart';
import '../models/certificate.dart';
import '../models/entity_model.dart';
import '../models/experience.dart';
import '../models/link_item.dart';
import '../models/portfolio_data.dart';
import '../models/profile.dart';
import '../models/project_model.dart';
import '../models/skill_model.dart';
import '../services/portfolio_repositry.dart';
import '../services/storage_service.dart';

class PortfolioProvider extends ChangeNotifier {
  PortfolioProvider(this._repo, this._storage) {
    _sub = _repo.watch().listen((d) {
      data = d ?? PortfolioData.seed();
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (e) {
      error = e.toString();
      loading = false;
      notifyListeners();
    });
  }

  final PortfolioRepository _repo;
  final StorageService _storage;
  late final StreamSubscription<PortfolioData?> _sub;

  PortfolioData data = PortfolioData.seed();
  bool loading = true;
  String? error;

  // ---------- derived ----------
  List<String> get categories {
    final set = <String>{};
    for (final p in data.projects) {
      if (p.category.trim().isNotEmpty) set.add(p.category.trim());
    }
    return ['All', ...set];
  }

  // ---------- persistence ----------
  Future<void> _commit() async {
    notifyListeners();
    try {
      await _repo.save(data);
    } catch (e) {
      error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // ---------- profile ----------
  Future<void> updateProfile(Profile p) {
    data.profile = p;
    return _commit();
  }

  /// Upload to Cloudinary, then save the URL in Firestore.
  Future<void> changePhoto(PickedFile f) async {
    final url = await _storage.upload(f, 'profile');
    final p = data.profile.copy()..photoUrl = url;
    await updateProfile(p);
  }

  Future<void> uploadCv(PickedFile f) async {
    final url = await _storage.upload(f, 'cv');
    final p = data.profile.copy()
      ..cvFileUrl = url
      ..cvFileName = f.name;
    await updateProfile(p);
  }

  Future<String> upload(PickedFile f, String folder) => _storage.upload(f, folder);

  // ---------- generic list ops ----------
  List<Entity> _listOf(Entity e) => switch (e) {
    Skill() => data.skills,
    Project() => data.projects,
    Experience() => data.experiences,
    Certificate() => data.certificates,
    LinkItem() => data.links,
    _ => throw ArgumentError('Unknown entity'),
  };

  List<Entity> entities(ManageTab t) => switch (t) {
    ManageTab.skills => data.skills,
    ManageTab.projects => data.projects,
    ManageTab.experience => data.experiences,
    ManageTab.certificates => data.certificates,
    ManageTab.links => data.links,
    _ => const <Entity>[],
  };

  Future<void> upsert(Entity e) {
    final l = _listOf(e);
    final i = l.indexWhere((x) => x.id == e.id);
    if (i >= 0) {
      l[i] = e;
    } else {
      l.add(e);
    }
    return _commit();
  }

  Future<void> remove(Entity e) {
    _listOf(e).removeWhere((x) => x.id == e.id);
    return _commit();
  }

  Future<void> move(Entity e, int dir) {
    final l = _listOf(e);
    final i = l.indexWhere((x) => x.id == e.id);
    final j = i + dir;
    if (i < 0 || j < 0 || j >= l.length) return Future.value();
    final t = l[i];
    l[i] = l[j];
    l[j] = t;
    return _commit();
  }

  // ---------- uploads overview ----------
  List<MapEntry<String, String>> get uploads {
    final out = <MapEntry<String, String>>[];
    void add(String label, String url) {
      if (url.isNotEmpty) out.add(MapEntry(label, url));
    }

    add('Profile photo', data.profile.photoUrl);
    add('CV file', data.profile.cvFileUrl);
    for (final p in data.projects) {
      add('${p.title} · cover', p.coverUrl);
      for (var i = 0; i < p.gallery.length; i++) {
        add('${p.title} · gallery ${i + 1}', p.gallery[i]);
      }
      add('${p.title} · file', p.fileUrl);
    }
    for (final c in data.certificates) {
      add('${c.title} · image', c.imageUrl);
      add('${c.title} · file', c.fileUrl);
    }
    return out;
  }

  // ---------- backup ----------
  String exportJson() => const JsonEncoder.withIndent('  ').convert(data.toMap());

  Future<void> importJson(String json) {
    data = PortfolioData.fromMap(Map<String, dynamic>.from(jsonDecode(json) as Map));
    return _commit();
  }

  Future<void> resetData() {
    data = PortfolioData.seed();
    return _commit();
  }

  // ---------- contact form ----------
  Future<void> saveMessage(String name, String email, String message) =>
      _repo.sendMessage(name: name, email: email, message: message);

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}