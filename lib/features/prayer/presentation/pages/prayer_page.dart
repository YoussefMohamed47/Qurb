import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/prayer/presentation/widgets/access_list.dart';
import 'package:qurb/features/prayer/presentation/widgets/countdown_text.dart';
import 'package:qurb/features/prayer/presentation/widgets/locate.dart';
import 'package:qurb/features/prayer/presentation/widgets/prayer_title.dart';
import 'package:qurb/features/prayer/presentation/widgets/sky_painter.dart';
import 'package:qurb/features/prayer/presentation/widgets/status_view.dart';

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: StatusView(
          builder: (context, status) {
            final shown =
                status.prayer?.current ?? status.prayer?.next ?? Prayer.isha;
            return ColoredBox(
              color: shown.sky.last,
              child: ListView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + 20,
                ),
                children: [
                  _Hero(status: status, shown: shown),
                  for (final item in status.strip) ...[
                    if (item.prayer == Prayer.dhuhr)
                      for (final extra in status.extraTimes)
                        _TimeRow(
                          name: extra.extra.title,
                          at: extra.at,
                          progress: extra.progress,
                        ),
                    _TimeRow(
                      name: item.prayer.nameOn(isJumuah: item.isJumuah),
                      at: item.at,
                      progress: item.progress,
                      isShown: item.prayer == shown,
                    ),
                  ],
                  if (status.missingAccess.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: AccessList(missing: status.missingAccess),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.status, required this.shown});

  final NowBarStatus status;
  final Prayer shown;

  @override
  Widget build(BuildContext context) {
    final prayer = status.prayer;
    return CustomPaint(
      painter: SkyPainter(shown),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 15),
        child: Column(
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top + 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
              child: Row(
                children: [
                  if (status.hasLocation) ...[
                    const Icon(
                      Icons.place_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(status.areaName ?? 'مكانك الحالي')),
                  ] else
                    const Spacer(),
                  IconButton(
                    tooltip: 'الإعدادات',
                    color: Colors.white,
                    icon: const Icon(Icons.tune),
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.settings),
                  ),
                ],
              ),
            ),
            if (status.shownDate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    status.shownDate.join('  |  '),
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            if (prayer == null)
              const _NoLocation()
            else
              _NextPrayer(prayer: prayer),
            // Room for the sun and the skyline.
            const SizedBox(height: 172),
          ],
        ),
      ),
    );
  }
}

class _NextPrayer extends StatelessWidget {
  const _NextPrayer({required this.prayer});

  final CurrentPrayer prayer;

  @override
  Widget build(BuildContext context) {
    final current = prayer.current;
    return Column(
      children: [
        if (current != null) const Text('حان الآن وقت'),
        FittedBox(
          child: PrayerTitle(
            (current ?? prayer.next).nameOn(isJumuah: prayer.isJumuah),
            size: 92,
          ),
        ),
        if (current != null)
          Text('التالية: ${prayer.next.nameOn(isJumuah: prayer.isNextJumuah)}'),
        CountdownText(
          until: prayer.nextAt,
          onDone: context.read<NowBarCubit>().load,
          style: const TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _NoLocation extends StatelessWidget {
  const _NoLocation();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 48, 28, 24),
      child: Column(
        spacing: 12,
        children: [
          const Text(
            'محتاجين نعرف مكانك',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          ),
          const Text(
            'المواقيت بتتحسب على الموبايل من موقعك التقريبي.',
            textAlign: TextAlign.center,
          ),
          LocateButton(
            label: 'حدّد مكاني',
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// The name, a bar that fills until the time comes, and the time.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.name,
    required this.at,
    required this.progress,
    this.isShown = false,
  });

  final String name;
  final DateTime at;
  final int progress;
  final bool isShown;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isShown ? AppColors.skySun.withValues(alpha: .16) : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 14,
        children: [
          // Fixed widths keep the bars the same length.
          SizedBox(
            width: 84,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                name,
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontWeight: FontWeight.w700,
                  fontSize: 26,
                  height: 1.8,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: progress / 100,
                minHeight: 5,
                borderRadius: BorderRadius.circular(3),
                backgroundColor: Colors.white.withValues(alpha: .2),
                color: AppColors.skySun.withValues(alpha: isShown ? 1 : .6),
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                formatClock(at),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: isShown ? FontWeight.w600 : FontWeight.w400,
                  color: isShown ? AppColors.skySun : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
