import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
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
                title: const Text('تجربة الـNow Bar'),
                subtitle: Text(
                  status.isPosted ? 'الإشعار ظاهر' : 'الإشعار مش ظاهر',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, Routes.nowBarTest),
              ),
            ),
          ],
        ),
      ),
    );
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

class _OffsetRow extends StatelessWidget {
  const _OffsetRow({required this.prayer, required this.minutes});

  final Prayer prayer;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NowBarCubit>();
    final sign = minutes > 0 ? '+' : '';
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
        IconButton(
          tooltip: 'زوّد دقيقة',
          icon: const Icon(Icons.add),
          onPressed: () => cubit.changeOffset(prayer, minutes + 1),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$sign${arabicDigits(minutes)}',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: 'نقّص دقيقة',
          icon: const Icon(Icons.remove),
          onPressed: () => cubit.changeOffset(prayer, minutes - 1),
        ),
      ],
    );
  }
}
