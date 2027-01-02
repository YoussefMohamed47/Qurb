import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/di/di.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_request_cubit.dart';
import 'package:qurb/features/adhkar/presentation/pages/adhkar_page.dart';
import 'package:qurb/features/adhkar/presentation/pages/reading_page.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';
import 'package:qurb/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:qurb/features/hadith/presentation/pages/hadith_page.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/pages/prayer_page.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/pages/quran_page.dart';

/// The main pages and the bar that moves between them.
class HomeShell extends StatefulWidget {
  const HomeShell({required this.prayer, super.key});

  /// The prayer that gives the app its colour.
  final Prayer prayer;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _prayer = 0;
  static const _quran = 1;
  static const _adhkar = 2;

  int _index = _prayer;

  /// A new value builds the list of the chapters again, with what was said since.
  int _visit = 0;

  /// Opens the chapter that a notification asked for. Back goes to the list of the chapters.
  Future<void> _openRequest(
    BuildContext context,
    ReadingRequest request,
  ) async {
    final navigator = Navigator.of(context)..popUntil((route) => route.isFirst);
    setState(() => _index = _adhkar);
    final reading = request.reading;
    if (reading == null) return;
    await navigator.pushNamed(
      Routes.reading,
      arguments: ReadingArguments(reading, request.done),
    );
    if (mounted) setState(() => _visit++);
  }

  /// Opens the hadith of a notification. Back goes to the prayer page.
  void _openHadith(BuildContext context, Hadith hadith) {
    final navigator = Navigator.of(context)..popUntil((route) => route.isFirst);
    setState(() => _index = _prayer);
    navigator.pushNamed(
      Routes.hadith,
      arguments: HadithArguments(hadith, context.read<HadithCubit>().share),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPrayer = _index == _prayer;
    final accent = Theme.of(context).colorScheme.primary;
    final selected = isPrayer ? AppColors.skySun : accent;
    final other = isPrayer ? Colors.white : AppColors.muted;
    Color color(Set<WidgetState> states) =>
        states.contains(WidgetState.selected) ? selected : other;
    final page = PopScope(
      // Back goes to the prayer page first.
      canPop: isPrayer,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = _prayer);
      },
      child: Scaffold(
        body: switch (_index) {
          _quran => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<MushafCubit>()..load()),
              BlocProvider.value(value: getIt<BookmarksCubit>()),
            ],
            child: const QuranPage(),
          ),
          _adhkar => BlocProvider(
            key: ValueKey(_visit),
            create: (_) => getIt<AdhkarCubit>()..load(),
            child: const AdhkarPage(),
          ),
          _ => const PrayerPage(),
        },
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
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                label: 'القرآن',
              ),
              NavigationDestination(icon: _Beads(), label: 'الأذكار'),
            ],
          ),
        ),
      ),
    );
    return MultiBlocProvider(
      // Not lazy: they ask at once whether a notification opened the app.
      providers: [
        BlocProvider(
          lazy: false,
          create: (_) => getIt<ReadingRequestCubit>()..check(),
        ),
        BlocProvider(lazy: false, create: (_) => getIt<HadithCubit>()..check()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ReadingRequestCubit, ReadingRequest?>(
            listener: (context, request) => _openRequest(context, request!),
          ),
          BlocListener<HadithCubit, Hadith?>(
            listener: (context, hadith) => _openHadith(context, hadith!),
          ),
        ],
        child: page,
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
