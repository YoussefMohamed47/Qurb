import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';

/// What the home screen hands to this page. [share] is false when it failed.
class HadithArguments {
  const HadithArguments(this.hadith, this.share);

  final Hadith hadith;
  final Future<bool> Function(Hadith) share;
}

/// The whole hadith of a notification, with its source and grade.
class HadithPage extends StatelessWidget {
  const HadithPage(this.arguments, {super.key});

  final HadithArguments arguments;

  Future<void> _share(BuildContext context) async {
    final toast = Toast.of(context);
    if (!await arguments.share(arguments.hadith)) {
      toast.error('المشاركة ما فتحتش. جرّب تاني.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hadith = arguments.hadith;
    return Scaffold(
      appBar: AppBar(title: const Text('حديث')),
      body: ListView(
        padding: pagePadding(context),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hadith.text,
                    style: const TextStyle(fontSize: 22, height: 1.9),
                  ),
                  const Divider(height: 32),
                  _Label('التخريج', hadith.attribution),
                  _Label('الدرجة', hadith.grade),
                  const _Label('المصدر', 'موسوعة الأحاديث النبوية'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  // Android itself shows that it was copied.
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: hadith.withSource)),
                  icon: const Icon(Icons.copy),
                  label: const Text('نسخ'),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.share),
                  label: const Text('مشاركة'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.name, this.value);

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$name: ',
          style: const TextStyle(color: AppColors.muted),
        ),
        TextSpan(text: value),
      ],
    ),
    style: const TextStyle(fontSize: 15, height: 1.8),
  );
}
