import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/di/di.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:qurb/features/adhkar/presentation/pages/adhkar_page.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/pages/prayer_page.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';

/// The main pages and the bar that moves between them.
class HomeShell extends StatefulWidget {
  const HomeShell({required this.prayer, super.key});

  /// The prayer that gives the app its colour.
  final Prayer prayer;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isPrayer = _index == 0;
    final accent = Theme.of(context).colorScheme.primary;
    final selected = isPrayer ? AppColors.skySun : accent;
    final other = isPrayer ? Colors.white : AppColors.muted;
    Color color(Set<WidgetState> states) =>
        states.contains(WidgetState.selected) ? selected : other;
    return PopScope(
      // Back goes to the prayer page first.
      canPop: isPrayer,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        body: isPrayer
            ? const PrayerPage()
            : BlocProvider(
                create: (_) => getIt<AdhkarCubit>()..load(),
                child: const AdhkarPage(),
              ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 68,
            elevation: 0,
            backgroundColor: isPrayer
                ? Color.alphaBlend(Colors.black26, widget.prayer.sky.last)
                : Colors.white,
            indicatorColor: selected.withValues(alpha: .14),
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(color: color(states)),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 12,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: color(states),
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.wb_twilight),
                label: 'الصلاة',
              ),
              NavigationDestination(icon: _Beads(), label: 'الأذكار'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Six beads in a ring. The Material icons have none.
class _Beads extends StatelessWidget {
  const _Beads();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: _BeadsPainter(IconTheme.of(context).color!),
  );
}

class _BeadsPainter extends CustomPainter {
  const _BeadsPainter(this.color);

  static const _centers = [
    Offset(12, 4.5),
    Offset(18, 8),
    Offset(18, 15),
    Offset(12, 18.5),
    Offset(6, 15),
    Offset(6, 8),
  ];

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (final center in _centers) {
      canvas.drawCircle(center, 2, paint);
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) => old.color != color;
}
