import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';
import 'package:qurb/features/widgets/presentation/cubit/widget_edit_cubit.dart';
import 'package:qurb/features/widgets/presentation/cubit/widget_edit_state.dart';
import 'package:qurb/features/widgets/presentation/widget_look.dart';

class WidgetEditPage extends StatelessWidget {
  const WidgetEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل الويدجت')),
      body: BlocBuilder<WidgetEditCubit, WidgetEditState>(
        builder: (context, state) {
          final widget = state.selected;
          final settings = state.settings;
          if (widget != null && settings != null) {
            return _Editor(state: state, widget: widget, settings: settings);
          }
          if (state.widgets != null) {
            return const _Message(
              'مفيش ويدجت على الشاشة لسه. دوس ضغطة طويلة على الشاشة الرئيسية، '
              'واختار الويدجتس، وبعدها قُرب.',
            );
          }
          if (state.failure != null) {
            return const _Message('ماقدرناش نقرا الويدجتس.');
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(text, textAlign: TextAlign.center),
          FilledButton(
            onPressed: context.read<WidgetEditCubit>().load,
            child: const Text('حدّث'),
          ),
        ],
      ),
    ),
  );
}

class _Editor extends StatelessWidget {
  const _Editor({
    required this.state,
    required this.widget,
    required this.settings,
  });

  final WidgetEditState state;
  final PlacedWidget widget;
  final WidgetSettings settings;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WidgetEditCubit>();
    final widgets = state.widgets!;
    return Column(
      children: [
        _Preview(state: state),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widgets.length > 1) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in widgets)
                      ChoiceChip(
                        label: Text(item.kind.title),
                        selected: item.id == widget.id,
                        onSelected: (_) => cubit.select(item.id),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              const _Heading('الستايل'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final style in WidgetStyle.values)
                    ChoiceChip(
                      label: Text(style.title),
                      selected: style == settings.style,
                      onSelected: (_) =>
                          cubit.change(settings.withStyle(style)),
                    ),
                ],
              ),
              if (widget.kind.hasFont) ...[
                const _Heading('خط اسم الصلاة'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final font in WidgetFont.values)
                      ChoiceChip(
                        label: Text(
                          font.title,
                          style: TextStyle(fontFamily: font.family),
                        ),
                        selected: font == settings.font,
                        onSelected: (_) =>
                            cubit.change(settings.copyWith(font: font)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _SliderRow(
                label: 'حجم الخط',
                value: settings.fontPercent,
                min: 60,
                max: 140,
                suffix: '٪',
                onChanged: (value) =>
                    cubit.change(settings.copyWith(fontPercent: value)),
              ),
              if (settings.hasBackground)
                _SliderRow(
                  label: 'الشفافية',
                  value: settings.transparency,
                  max: 100,
                  suffix: '٪',
                  onChanged: (value) =>
                      cubit.change(settings.copyWith(transparency: value)),
                ),
              if (settings.hasBackground)
                _SliderRow(
                  label: 'استدارة الحواف',
                  value: settings.cornerRadius,
                  max: 40,
                  onChanged: (value) =>
                      cubit.change(settings.copyWith(cornerRadius: value)),
                ),
              const _Heading('لون الكلام'),
              _ColorRow(
                selected: settings.textColor,
                onSelected: (color) =>
                    cubit.change(settings.copyWith(textColor: color!)),
              ),
              if (settings.hasBackgroundColor) ...[
                const _Heading('لون الخلفية'),
                _ColorRow(
                  automatic: settings.style == WidgetStyle.color
                      ? 'لون الصلاة الجاية'
                      : 'زجاج غامق',
                  selected: settings.backgroundColor,
                  onSelected: (color) =>
                      cubit.change(settings.copyWith(backgroundColor: color)),
                ),
              ],
              if (widget.elements.isNotEmpty || widget.kind.hasExtraTimes) ...[
                const _Heading('اللي يظهر'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final element in widget.elements)
                      FilterChip(
                        label: Text(element.title),
                        selected: !settings.hidden.contains(element),
                        onSelected: (_) =>
                            cubit.change(settings.toggle(element)),
                      ),
                    if (widget.kind.hasExtraTimes)
                      for (final extra in ExtraTime.values)
                        FilterChip(
                          label: Text(extra.title),
                          selected: settings.extraTimes.contains(extra),
                          onSelected: (_) =>
                              cubit.change(settings.toggleExtraTime(extra)),
                        ),
                  ],
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.hasChanges ? () => _save(context) : null,
              child: const Text('حفظ'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context) async {
    final toast = Toast.of(context);
    final isSaved = await context.read<WidgetEditCubit>().save();
    isSaved ? toast.success('اتحفظ') : toast.error('ماقدرناش نحفظ. جرّب تاني.');
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.state});

  final WidgetEditState state;

  @override
  Widget build(BuildContext context) {
    final picture = state.picture;
    return Container(
      width: double.infinity,
      height: 220,
      color: Theme.of(context).colorScheme.primary,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      alignment: Alignment.center,
      child: picture != null
          ? Image.memory(
              picture,
              gaplessPlayback: true,
              semanticLabel: 'شكل الويدجت',
            )
          : Text(
              state.failure != null
                  ? 'ماقدرناش نرسم الشكل'
                  : state.isPlaceUnknown
                  ? 'الشكل هيظهر بعد تحديد المكان'
                  : '',
              style: const TextStyle(color: Colors.white),
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.min = 0,
    this.suffix = '',
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String suffix;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = '${arabicDigits(value)}$suffix';
    return Row(
      children: [
        SizedBox(width: 104, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            semanticFormatterCallback: (_) => '$label $text',
            onChanged: (value) => onChanged(value.round()),
          ),
        ),
        SizedBox(width: 48, child: Text(text, textAlign: TextAlign.end)),
      ],
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.selected,
    required this.onSelected,
    this.automatic,
  });

  final int? selected;
  final ValueChanged<int?> onSelected;

  /// The name of the choice without a fixed colour, if there is one.
  final String? automatic;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (automatic != null)
        ChoiceChip(
          label: Text(automatic!),
          selected: selected == null,
          onSelected: (_) => onSelected(null),
        ),
      for (final (name, color) in widgetColors)
        _ColorDot(
          name: name,
          color: color,
          isSelected: selected == color.toARGB32(),
          onTap: () => onSelected(color.toARGB32()),
        ),
    ],
  );
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.name,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    button: true,
    selected: isSelected,
    child: InkResponse(
      onTap: onTap,
      radius: 26,
      child: Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            width: 2.5,
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: AppColors.line),
          ),
        ),
      ),
    ),
  );
}
