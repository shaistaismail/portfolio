import 'dart:async';

import 'package:flutter/material.dart';

import '../core/contsatnt.dart';



/// Scroll position, open panels, edit mode and toast messages.
class UiProvider extends ChangeNotifier {
  UiProvider() {
    scroll.addListener(_onScroll);
  }

  final scroll = ScrollController();
  final Map<String, GlobalKey> keys = {
    'home': GlobalKey(),
    for (final s in kMenuSections) s.id: GlobalKey(),
  };

  bool editMode = false;
  bool menuOpen = false;
  bool themeOpen = false;
  bool fabOpen = false;
  bool showTop = false;
  double progress = 0;
  String active = 'about';
  String? toast;
  Timer? _toastTimer;

  void _onScroll() {
    if (!scroll.hasClients) return;
    final max = scroll.position.maxScrollExtent;
    final p = max <= 0 ? 0.0 : (scroll.offset / max).clamp(0.0, 1.0);
    final top = scroll.offset > 400;

    String current = active;
    for (final s in kMenuSections) {
      final ctx = keys[s.id]?.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= 160) current = s.id;
    }

    if ((p - progress).abs() > 0.004 || top != showTop || current != active) {
      progress = p;
      showTop = top;
      active = current;
      notifyListeners();
    }
  }

  Future<void> scrollTo(String id) async {
    menuOpen = false;
    notifyListeners();
    final ctx = keys[id]?.currentContext;
    if (ctx == null) return;
    await Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 550), curve: Curves.easeInOutCubic);
  }

  void scrollToTop() => scroll.animateTo(0,
      duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic);

  void setEdit(bool v) {
    editMode = v;
    fabOpen = false;
    showToast(v ? 'Edit mode ON' : 'Edit mode OFF');
  }

  void toggleMenu() {
    menuOpen = !menuOpen;
    themeOpen = false;
    notifyListeners();
  }

  void toggleTheme() {
    themeOpen = !themeOpen;
    menuOpen = false;
    notifyListeners();
  }

  void closePanels() {
    menuOpen = false;
    themeOpen = false;
    notifyListeners();
  }

  void toggleFab() {
    fabOpen = !fabOpen;
    notifyListeners();
  }

  void closeFab() {
    if (!fabOpen) return;
    fabOpen = false;
    notifyListeners();
  }

  void showToast(String msg) {
    toast = msg;
    notifyListeners();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 1800), () {
      toast = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    scroll.dispose();
    super.dispose();
  }
}