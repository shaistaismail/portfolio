import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

/// Skills ka auto-scroll hone wala text: "✦ Flutter  ✦ Firebase ..."
class Marquee extends StatefulWidget {
  final List<String> items;
  final bool animate;
  const Marquee({super.key, required this.items, required this.animate});

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> {
  final _c = ScrollController();
  bool _alive = true;
  static const _speed = 45.0; // pixels per second

  // kam items hon to zyada baar repeat karo taake screen bhar jaye
  int get _reps => widget.items.length < 5 ? 6 : 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loop());
  }

  Future<void> _loop() async {
    while (_alive && mounted) {
      if (!widget.animate ||
          widget.items.isEmpty ||
          !_c.hasClients ||
          _c.position.maxScrollExtent <= 0) {
        await Future.delayed(const Duration(seconds: 1));
        continue;
      }
      // ek poora set guzar jaye to 0 par jump (user ko pata nahi chalta)
      final oneSet = (_c.position.maxScrollExtent + _c.position.viewportDimension) / _reps;
      final target = oneSet.clamp(1.0, _c.position.maxScrollExtent);
      final ms = (((target - _c.offset) / _speed) * 1000).round();
      if (ms <= 0) {
        _c.jumpTo(0);
        continue;
      }
      await _c.animateTo(target, duration: Duration(milliseconds: ms), curve: Curves.linear);
      if (!_alive || !_c.hasClients) break;
      _c.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _alive = false;
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final style = TextStyle(fontWeight: FontWeight.w600, color: AppTheme.muted(context));
    final all = [for (var i = 0; i < _reps; i++) ...widget.items];

    return SizedBox(
      height: 34,
      child: ListView.builder(
        controller: _c,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: all.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 26),
          child: Center(child: Text('✦ ${all[i]}', style: style)),
        ),
      ),
    );
  }
}