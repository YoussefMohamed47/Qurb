import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/widgets/access_list.dart';
import 'package:qurb/features/prayer/presentation/widgets/locate.dart';
import 'package:qurb/features/prayer/presentation/widgets/status_view.dart';

class NowBarStatusPage extends StatelessWidget {
  const NowBarStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حالة الـNow Bar')),
      body: StatusView(
        builder: (context, status) => ListView(
          padding: pagePadding(context),
          children: [
            Card(child: Column(children: _checks(context, status))),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'اقفل الشاشة وبص على الـNow Bar وشاشة القفل والإشعارات. '
                'ممكن مايظهرش طول ما التطبيق مفتوح.',
                style: TextStyle(color: AppColors.muted, fontSize: 15),
              ),
            ),
            if (status.missingAccess.isNotEmpty) ...[
              AccessList(missing: status.missingAccess),
              const SizedBox(height: 16),
            ],
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'سامسونج عندها قائمة تانية اسمها "التطبيقات في وضع السكون". '
                  'من الإعدادات، افتح البطارية، وبعدها حدود استخدام الخلفية، '
                  'وضيف قُرب في "التطبيقات التي لا تدخل في وضع السكون أبدًا".',
                  style: TextStyle(fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _openPromotionSettings(context),
              child: const Text('إعدادات الإشعارات المميزة'),
            ),
            if (kDebugMode)
              for (final (prayer, label) in const [
                (Prayer.asr, 'جرّب إشعار الأذان'),
                (Prayer.fajr, 'جرّب إشعار أذان الفجر'),
              ])
                OutlinedButton(
                  onPressed: () => context.read<NowBarCubit>().tryAdhan(prayer),
                  child: Text(label),
                ),
          ],
        ),
      ),
    );
  }

  /// A failed check says why, and opens the fix when there is one.
  List<Widget> _checks(BuildContext context, NowBarStatus status) {
    final cubit = context.read<NowBarCubit>();
    final (whyNotPosted, fixPosting) = switch (status.notPostedReason) {
      null => (null, null),
      NotPostedReason.notificationsOff => (
        'الإشعارات مقفولة. دوس للسماح.',
        () => cubit.requestAccess(Access.notifications),
      ),
      NotPostedReason.noLocation => (
        'المكان لسه مش معروف. دوس لتحديده.',
        () => locate(context),
      ),
      NotPostedReason.dismissed => (
        'الإشعار اتمسح. دوس عشان يظهر تاني.',
        cubit.showAgain,
      ),
    };
    void openSettings() => _openPromotionSettings(context);
    return [
      _Check(
        'الإشعار متبعت',
        passed: status.isPosted,
        reason: whyNotPosted,
        onFix: fixPosting,
      ),
      _Check(
        'النظام يسمح بالإشعار المميز',
        passed: status.canPostPromoted,
        reason: 'مقفول من إعدادات الموبايل. دوس لفتحها.',
        onFix: openSettings,
      ),
      _Check(
        'الإشعار مستوفي الشروط',
        passed: status.hasPromotable,
        reason: whyNotPosted ?? 'النظام رفض شكل الإشعار.',
        onFix: fixPosting,
      ),
      _Check(
        'النظام اعتبره إشعار مميز',
        passed: status.isPromoted,
        reason:
            whyNotPosted ??
            'ده قرار النظام. دوس لفتح إعداداته، أو جرّب النوع التاني.',
        onFix: fixPosting ?? openSettings,
      ),
      _Check(
        'المنبهات الدقيقة مسموحة',
        passed: status.exactAlarmsAllowed,
        reason: 'المفروض مسموحة لوحدها. امسح التطبيق ونزّله تاني.',
      ),
    ];
  }

  Future<void> _openPromotionSettings(BuildContext context) async {
    final toast = Toast.of(context);
    final opened = await context.read<NowBarCubit>().openPromotionSettings();
    if (!opened) {
      toast.error('الشاشة دي مش موجودة على الموبايل ده.');
    }
  }
}

class _Check extends StatelessWidget {
  const _Check(this.label, {required this.passed, this.reason, this.onFix});

  final String label;
  final bool passed;
  final String? reason;
  final VoidCallback? onFix;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: passed || reason == null ? null : Text(reason!),
    onTap: passed ? null : onFix,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(passed ? 'نعم' : 'لا', style: const TextStyle(fontSize: 15)),
        Icon(
          passed ? Icons.check : Icons.close,
          color: passed ? AppColors.good : AppColors.bad,
        ),
        if (!passed && onFix != null) const Icon(Icons.chevron_right),
      ],
    ),
  );
}
