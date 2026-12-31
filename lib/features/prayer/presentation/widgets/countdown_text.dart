import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qurb/core/format/arabic_format.dart';

/// Rebuilds itself every second, and nothing around it.
class CountdownText extends StatefulWidget {
  const CountdownText({
    required this.until,
    required this.onDone,
    required this.style,
    super.key,
  });

  final DateTime until;
  final VoidCallback onDone;
  final TextStyle style;

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  late final Timer _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(CountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.until != widget.until) _done = false;
  }

  void _tick() {
    setState(() {});
    if (!_done && !DateTime.now().isBefore(widget.until)) {
      _done = true;
      widget.onDone();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
    formatCountdown(widget.until.difference(DateTime.now())),
    textDirection: TextDirection.ltr,
    style: widget.style,
  );
}
