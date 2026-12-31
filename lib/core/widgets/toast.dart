import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qurb/core/theme/app_theme.dart';

/// A short message that floats under the title of the page, away from the buttons at the bottom, and
/// leaves by itself or with a tap. A new one replaces the last one.
///
/// Take it with [Toast.of] before an `await`, then [show] the result.
class Toast {
  const Toast._(this._overlay);

  factory Toast.of(BuildContext context) =>
      Toast._(Overlay.of(context, rootOverlay: true));

  static OverlayEntry? _shown;

  final OverlayState _overlay;

  void error(String message) => _show(message, Icons.error_outline);

  void success(String message) => _show(message, Icons.check_circle_outline);

  void info(String message) => _show(message, Icons.info_outline);

  void _show(String message, IconData icon) {
    if (!_overlay.mounted) return;
    _shown?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        message: message,
        icon: icon,
        onDone: () {
          if (_shown != entry) return;
          _shown = null;
          entry.remove();
        },
        onDisposed: () {
          if (_shown == entry) _shown = null;
        },
      ),
    );
    _shown = entry;
    _overlay.insert(entry);
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.message,
    required this.icon,
    required this.onDone,
    required this.onDisposed,
  });

  final String message;
  final IconData icon;
  final VoidCallback onDone;
  final VoidCallback onDisposed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..forward();
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _timer = Timer(const Duration(seconds: 4), _leave);
  }

  Future<void> _leave() async {
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    widget.onDisposed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
    left: 20,
    right: 20,
    child: FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -.4),
          end: Offset.zero,
        ).animate(_curve),
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: AppColors.ink,
              elevation: 6,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _leave,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      Icon(widget.icon, color: AppColors.sun, size: 22),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
