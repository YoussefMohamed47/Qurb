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
import 'package:qurb/features/prayer/presentation/widgets/sky_arc.dart';
import 'package:qurb/features/prayer/presentation/widgets/status_view.dart';

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: StatusView(
          builder: (context, status) => ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 20,
            ),
            children: [
              _Hero(status: status),
              if (status.times.isNotEmpty) _TimesList(status: status),
              if (status.missingAccess.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: AccessList(missing: status.missingAccess),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.status});

  final NowBarStatus status;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final prayer = status.prayer;
    return ColoredBox(
      color: accent,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 16),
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
            if (prayer == null)
              const _NoLocation()
            else
              _NextPrayer(prayer: prayer),
            SkyArc(
              times: status.times.values.toList(),
              ground: Color.lerp(accent, Colors.black, .3)!,
            ),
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
        Text(current == null ? 'الصلاة التالية' : 'حان الآن وقت'),
        FittedBox(child: PrayerTitle(current ?? prayer.next)),
        if (current != null) Text('التالية: ${prayer.next.arabicName}'),
        CountdownText(
          until: prayer.nextAt,
          onDone: context.read<NowBarCubit>().load,
          style: const TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
        Text(
          'الأذان ${formatClock(prayer.nextAt)}',
          style: const TextStyle(fontSize: 17),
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

class _TimesList extends StatelessWidget {
  const _TimesList({required this.status});

  final NowBarStatus status;

  @override
  Widget build(BuildContext context) {
    final active = status.prayer?.current ?? status.prayer?.next;
    final now = DateTime.now();
    return ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          for (final MapEntry(key: prayer, value: time) in status.times.entries)
            _TimeRow(
              prayer: prayer,
              time: time,
              // After Isha the next Fajr is tomorrow's, so today's row stays plain.
              isActive:
                  prayer == active &&
                  (status.prayer?.current != null || time.isAfter(now)),
              isPast: time.isBefore(now),
            ),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.prayer,
    required this.time,
    required this.isActive,
    required this.isPast,
  });

  final Prayer prayer;
  final DateTime time;
  final bool isActive;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final ink = isPast && !isActive ? AppColors.muted : AppColors.ink;
    return ColoredBox(
      color: isActive
          ? prayer.color.withValues(alpha: .12)
          : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
        child: Row(
          children: [
            CircleAvatar(radius: 6, backgroundColor: prayer.color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                prayer.arabicName,
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontWeight: FontWeight.w700,
                  fontSize: 27,
                  height: 1.8,
                  color: ink,
                ),
              ),
            ),
            Text(
              formatClock(time),
              style: TextStyle(
                fontSize: 17,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? prayer.color : ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
