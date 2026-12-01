import 'dart:async';
import 'package:flutter/material.dart';

/// "I build  fast web apps|" typewriter effect.
class TypingText extends StatefulWidget {
  final List<String> words;
  final bool animate;
  final TextStyle style;
  const TypingText({super.key, required this.words, required this.animate, required this.style});

  @override
  State<TypingText> createState() => _TypingTextState();
}

class _TypingTextState extends State<TypingText> {
  Timer? _t;
  int _w = 0, _c = 0, _hold = 0;
  bool _del = false;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 70), (_) => _tick());
  }

  void _tick() {
    if (!widget.animate || widget.words.isEmpty || !mounted) return;
    if (_hold > 0) {
      _hold--;
      return;
    }
    final word = widget.words[_w % widget.words.length];
    setState(() {
      if (!_del) {
        if (_c < word.length) {
          _c++;
        } else {
          _hold = 18;
          _del = true;
        }
      } else if (_c > 0) {
        _c--;
      } else {
        _del = false;
        _w = (_w + 1) % widget.words.length;
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.words.isEmpty) return const SizedBox.shrink();
    final word = widget.words[_w % widget.words.length];
    final text = widget.animate ? word.substring(0, _c.clamp(0, word.length)) : widget.words.first;
    return Text(widget.animate ? '$text|' : text, style: widget.style);
  }
}