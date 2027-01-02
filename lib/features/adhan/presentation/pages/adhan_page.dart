import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/adhan/domain/adhan_settings.dart';
import 'package:qurb/features/adhan/presentation/cubit/adhan_cubit.dart';
import 'package:qurb/features/adhan/presentation/cubit/adhan_state.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';

class AdhanPage extends StatefulWidget {
  const AdhanPage({super.key});

  @override
  State<AdhanPage> createState() => _AdhanPageState();
}

class _AdhanPageState extends State<AdhanPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A preview belongs to this page: it does not go on after the user leaves the app.
    _lifecycle = AppLifecycleListener(
      onHide: () => context.read<AdhanCubit>().stopPreview(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأذان')),
      body: BlocConsumer<AdhanCubit, AdhanState>(
        // Only a new failure: the last one stays in the state while a voice plays or stops.
        listenWhen: (previous, current) =>
            current.failure != null &&
            current.failure != previous.failure &&
            current.settings != null,
        listener: (context, _) =>
            Toast.of(context).error('ماقدرناش ننفذ ده. جرّب تاني.'),
        buildWhen: (previous, current) =>
            previous.settings != current.settings ||
            previous.failure != current.failure,
        builder: (context, state) {
          final settings = state.settings;
          if (settings != null) return _Settings(settings);
          if (state.failure == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                const Text('ماقدرناش نقرا إعدادات الأذان.'),
                FilledButton(
                  onPressed: context.read<AdhanCubit>().load,
                  child: const Text('حاول تاني'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings(this.settings);

  final AdhanSettings settings;

  @override
  Widget build(BuildContext context) => ListView(
    padding: pagePadding(context),
    children: [
      _PrayersCard(
        title: 'إشعار الأذان',
        off: settings.off,
        onToggle: context.read<AdhanCubit>().toggle,
      ),
      const SizedBox(height: 16),
      _PrayersCard(
        title: 'حديث عن فضل الصلاة',
        note: 'مع إشعار الأذان. ولو أذان الصلاة مقفول، بييجي لوحده من غير صوت.',
        off: settings.virtueOff,
        onToggle: context.read<AdhanCubit>().toggleVirtue,
      ),
      const SizedBox(height: 16),
      _ExtrasCard(off: settings.extraOff),
      const SizedBox(height: 16),
      _VoicesCard(title: 'المؤذن', settings: settings, isFajr: false),
      const SizedBox(height: 16),
      _VoicesCard(title: 'مؤذن الفجر', settings: settings, isFajr: true),
      const SizedBox(height: 16),
      const Text(
        'مستوى صوت الأذان هو مستوى صوت المنبه. ولو الموبايل صامت أو على '
        'الاهتزاز أو عدم الإزعاج، الإشعار بييجي من غير صوت.\n'
        'التسجيلات من إسلام ويب، للاستخدام الشخصي.',
        style: TextStyle(color: AppColors.muted, fontSize: 15),
      ),
    ],
  );
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  );
}

class _PrayersCard extends StatelessWidget {
  const _PrayersCard({
    required this.title,
    required this.off,
    required this.onToggle,
    this.note,
  });

  final String title;
  final String? note;
  final Set<Prayer> off;
  final ValueChanged<Prayer> onToggle;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardTitle(title),
        if (note case final note?)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            child: Text(
              note,
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
          ),
        for (final prayer in Prayer.values)
          SwitchListTile(
            secondary: CircleAvatar(radius: 6, backgroundColor: prayer.color),
            title: Text(
              prayer.arabicName,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontWeight: FontWeight.w700,
                fontSize: 23,
                height: 1.8,
              ),
            ),
            value: !off.contains(prayer),
            onChanged: (_) => onToggle(prayer),
          ),
      ],
    ),
  );
}

class _ExtrasCard extends StatelessWidget {
  const _ExtrasCard({required this.off});

  final Set<ExtraTime> off;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CardTitle('إشعار من غير أذان'),
        for (final extra in ExtraTime.values)
          SwitchListTile(
            title: Text(extra.title),
            subtitle: Text(switch (extra) {
              ExtraTime.sunrise => 'لما الشمس تشرق',
              ExtraTime.duha => 'مع حديث عن صلاة الضحى',
            }),
            value: !off.contains(extra),
            onChanged: (_) => context.read<AdhanCubit>().toggleExtra(extra),
          ),
      ],
    ),
  );
}

class _VoicesCard extends StatelessWidget {
  const _VoicesCard({
    required this.title,
    required this.settings,
    required this.isFajr,
  });

  final String title;
  final AdhanSettings settings;
  final bool isFajr;

  @override
  Widget build(BuildContext context) {
    final voices = settings.voicesFor(isFajr: isFajr);
    return Card(
      child: RadioGroup<String?>(
        groupValue: settings.chosen(isFajr: isFajr),
        onChanged: (id) =>
            context.read<AdhanCubit>().choose(id, isFajr: isFajr),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(title),
            if (voices.isEmpty)
              const Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 14),
                child: Text(
                  'مفيش تسجيلات في النسخة دي، فالإشعار هييجي من غير صوت.',
                  style: TextStyle(color: AppColors.muted, fontSize: 15),
                ),
              )
            else
              const RadioListTile<String?>(
                value: null,
                title: Text('عشوائي'),
                subtitle: Text('مؤذن مختلف كل مرة'),
              ),
            for (final voice in voices)
              RadioListTile<String?>(
                value: voice.id,
                title: Text(voice.name),
                secondary: _PreviewButton(voice),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewButton extends StatelessWidget {
  const _PreviewButton(this.voice);

  final Voice voice;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<AdhanCubit, AdhanState, bool>(
        selector: (state) => state.playing == voice.id,
        builder: (context, isPlaying) => IconButton(
          tooltip: isPlaying ? 'وقّف ${voice.name}' : 'اسمع ${voice.name}',
          icon: Icon(isPlaying ? Icons.stop_circle : Icons.play_circle),
          color: Theme.of(context).colorScheme.primary,
          onPressed: () => _toggle(context),
        ),
      );

  Future<void> _toggle(BuildContext context) async {
    final toast = Toast.of(context);
    if (await context.read<AdhanCubit>().togglePreview(voice.id)) return;
    toast.error('ماقدرناش نشغّل التسجيل.');
  }
}
