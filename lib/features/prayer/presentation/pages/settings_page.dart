import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/prayer/presentation/widgets/locate.dart';
import 'package:qurb/features/prayer/presentation/widgets/status_view.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: StatusView(
        builder: (context, status) => ListView(
          padding: pagePadding(context),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('المكان'),
                    subtitle: Text(
                      status.hasLocation
                          ? status.areaName ?? 'معروف، والاسم محتاج إنترنت'
                          : 'لسه مش معروف',
                    ),
                    trailing: const LocateButton(label: 'تحديث'),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('طريقة الحساب'),
                    subtitle: Text(methodName(status.method)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickMethod(context, status),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تعديل المواقيت بالدقائق',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    for (final prayer in Prayer.values)
                      _OffsetRow(
                        prayer: prayer,
                        minutes: status.offsets[prayer] ?? 0,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _ExtraTimesCard(
              title: 'أوقات زيادة في الشاشة الرئيسية',
              chosen: status.homeExtraTimes,
              onToggle: context.read<NowBarCubit>().toggleHomeExtraTime,
            ),
            const SizedBox(height: 16),
            _ExtraTimesCard(
              title: 'أوقات زيادة في الـNow Bar',
              note: 'العدّاد هيعدّ لها كمان، من غير أذان',
              chosen: status.nowBarExtraTimes,
              onToggle: context.read<NowBarCubit>().toggleNowBarExtraTime,
            ),
            const SizedBox(height: 16),
            _DateCard(status: status),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('الأذان'),
                subtitle: const Text('المؤذن، وتشغيل أو قفل كل صلاة'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, Routes.adhan),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                title: const Text('ذكر كل ساعة'),
                subtitle: const Text('إشعار من حصن المسلم، ليل ونهار'),
                value: status.isHourlyDhikrOn,
                onChanged: (isOn) =>
                    context.read<NowBarCubit>().switchHourlyDhikr(isOn: isOn),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('الويدجتس'),
                subtitle: const Text('الستايل والخط والألوان والعناصر'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, Routes.widgets),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('حالة الـNow Bar'),
                subtitle: Text(
                  status.isPosted ? 'الإشعار ظاهر' : 'الإشعار مش ظاهر',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, Routes.nowBarStatus),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('مصدر نص القرآن'),
                subtitle: const Text('مشروع تنزيل، tanzil.net'),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openQuranSource(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openQuranSource(BuildContext context) async {
    final toast = Toast.of(context);
    if (await context.read<NowBarCubit>().openQuranSource()) return;
    toast.error('ماقدرناش نفتح الموقع.');
  }

  Future<void> _pickMethod(BuildContext context, NowBarStatus status) async {
    final cubit = context.read<NowBarCubit>();
    final method = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => RadioGroup<String>(
        groupValue: status.method,
        onChanged: (value) => Navigator.pop(context, value),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final method in status.methods)
              RadioListTile(value: method, title: Text(methodName(method))),
          ],
        ),
      ),
    );
    if (method != null) await cubit.selectMethod(method);
  }
}

class _ExtraTimesCard extends StatelessWidget {
  const _ExtraTimesCard({
    required this.title,
    required this.chosen,
    required this.onToggle,
    this.note,
  });

  final String title;
  final String? note;
  final Set<ExtraTime> chosen;
  final ValueChanged<ExtraTime> onToggle;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 0),
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(note, style: const TextStyle(color: AppColors.muted)),
            ),
          for (final extra in ExtraTime.values)
            CheckboxListTile(
              title: Text(extra.title),
              value: chosen.contains(extra),
              onChanged: (_) => onToggle(extra),
            ),
        ],
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.status});

  final NowBarStatus status;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NowBarCubit>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التاريخ في الشاشة الرئيسية',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final part in DatePart.values)
                  FilterChip(
                    label: Text(part.title),
                    selected: !status.hiddenDateParts.contains(part),
                    onSelected: (_) => cubit.toggleDatePart(part),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تعديل الهجري بالأيام',
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        status.date[DatePart.hijri] ?? '',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                _Stepper(
                  value: status.hijriAdjustment,
                  unit: 'يوم',
                  onChanged: cubit.changeHijriAdjustment,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OffsetRow extends StatelessWidget {
  const _OffsetRow({required this.prayer, required this.minutes});

  final Prayer prayer;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NowBarCubit>();
    return Row(
      children: [
        CircleAvatar(radius: 6, backgroundColor: prayer.color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            prayer.arabicName,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              fontWeight: FontWeight.w700,
              fontSize: 23,
              height: 1.8,
            ),
          ),
        ),
        _Stepper(
          value: minutes,
          unit: 'دقيقة',
          onChanged: (value) => cubit.changeOffset(prayer, value),
        ),
      ],
    );
  }
}

/// A signed number between two buttons.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.unit,
    required this.onChanged,
  });

  final int value;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final sign = value > 0 ? '+' : '';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'زوّد $unit',
          icon: const Icon(Icons.add),
          onPressed: () => onChanged(value + 1),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$sign${arabicDigits(value)}',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: 'نقّص $unit',
          icon: const Icon(Icons.remove),
          onPressed: () => onChanged(value - 1),
        ),
      ],
    );
  }
}
