import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/presentation/adhkar_look.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_state.dart';
import 'package:qurb/features/adhkar/presentation/widgets/dhikr_text.dart';

/// What the list hands to this page: the chapter, and what was said of it today.
class ReadingArguments {
  const ReadingArguments(this.reading, this.done);

  final Reading reading;
  final Map<int, int> done;
}

class ReadingPage extends StatelessWidget {
  const ReadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReadingCubit>();
    return BlocConsumer<ReadingCubit, ReadingState>(
      listenWhen: (previous, current) =>
          current.isNotSaved && !previous.isNotSaved,
      listener: (context, _) => Toast.of(
        context,
      ).error('كمّل عادي، بس العدّاد مش هيتحفظ لما تقفل الباب.'),
      builder: (context, state) => Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        appBar: AppBar(
          title: Text(
            state.reading.title,
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
          actions: [
            IconButton(
              tooltip: 'الباب من الأول',
              disabledColor: Colors.white38,
              icon: const Icon(Icons.replay),
              onPressed: state.done.isEmpty ? null : cubit.restart,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: state.isFinished
                ? _Finished(onRestart: cubit.restart)
                : _Reader(state: state),
          ),
        ),
      ),
    );
  }
}

class _Reader extends StatelessWidget {
  const _Reader({required this.state});

  final ReadingState state;

  void _count(BuildContext context) {
    if (state.remaining <= 0) return;
    // The last one feels stronger, so he knows without looking.
    if (state.remaining == 1) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    context.read<ReadingCubit>().count();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReadingCubit>();
    final chapter = state.reading.chapter;
    final dhikr = state.dhikr;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: Card(
            child: InkWell(
              onTap: () => _count(context),
              // A new dhikr starts at its top.
              child: ListView(
                key: ValueKey(dhikr.id),
                padding: const EdgeInsets.all(22),
                children: [
                  if (state.index == 0 && chapter.introParts.isNotEmpty) ...[
                    DhikrText(chapter.introParts, size: 18),
                    DhikrNotes(chapter.introNotes),
                    const Divider(height: 32),
                  ],
                  DhikrText(dhikr.parts),
                  const Divider(height: 32),
                  _Label('المصدر', 'حصن المسلم، رقم ${arabicDigits(dhikr.id)}'),
                  _Label('الدرجة', dhikr.grading.arabicText),
                  if (dhikr.dorar case final verdict?) _Label('الحكم', verdict),
                  const SizedBox(height: 8),
                  DhikrNotes(dhikr.notes),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _MoveButton(
              tooltip: 'الذكر السابق',
              icon: Icons.chevron_left,
              onPressed: state.hasPrevious ? cubit.previous : null,
            ),
            _Counter(state: state, onTap: () => _count(context)),
            _MoveButton(
              tooltip: 'الذكر التالي',
              icon: Icons.chevron_right,
              onPressed: state.hasNext ? cubit.next : null,
            ),
          ],
        ),
        Text(
          '${arabicDigits(state.index + 1)} من ${arabicDigits(state.adhkar.length)}',
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ],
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

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    iconSize: 36,
    color: Colors.white,
    disabledColor: Colors.white38,
    icon: Icon(icon),
    onPressed: onPressed,
  );
}

/// How many are left. The ring fills as they are said.
class _Counter extends StatelessWidget {
  const _Counter({required this.state, required this.onTap});

  static const _size = 132.0;

  final ReadingState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final count = state.dhikr.count;
    final remaining = state.remaining;
    return Semantics(
      button: true,
      label: 'عدّ، باقي ${arabicDigits(remaining)}',
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Material(
              color: Colors.white,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: remaining == 0
                      ? Icon(Icons.check, size: 56, color: accent)
                      : FittedBox(
                          child: Column(
                            children: [
                              Text(
                                arabicDigits(remaining),
                                style: TextStyle(
                                  fontSize: 52,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: accent,
                                ),
                              ),
                              Text(
                                count == 1
                                    ? 'مرة واحدة'
                                    : 'باقي من ${arabicDigits(count)}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
            IgnorePointer(
              child: CircularProgressIndicator(
                value: 1 - remaining / count,
                strokeWidth: 7,
                color: AppColors.sun,
                backgroundColor: Colors.white24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Finished extends StatelessWidget {
  const _Finished({required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        const Icon(Icons.check_circle_outline, size: 72, color: Colors.white),
        const Text(
          'خلصت الباب',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Theme.of(context).colorScheme.primary,
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text('رجوع للأذكار'),
        ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white, width: 1.5),
          ),
          onPressed: onRestart,
          child: const Text('من الأول'),
        ),
      ],
    ),
  );
}
