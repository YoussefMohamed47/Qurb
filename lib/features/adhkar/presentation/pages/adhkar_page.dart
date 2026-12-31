import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/presentation/adhkar_look.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_state.dart';
import 'package:qurb/features/adhkar/presentation/pages/reading_page.dart';

class AdhkarPage extends StatelessWidget {
  const AdhkarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار')),
      body: BlocConsumer<AdhkarCubit, AdhkarState>(
        // The chapters still open. Without a book the page itself says so.
        listenWhen: (previous, current) =>
            current.failure != null &&
            previous.failure == null &&
            current.book != null,
        listener: (context, _) =>
            Toast.of(context).error('ماقدرناش نقرا اللي خلصته النهارده.'),
        builder: (context, state) {
          final book = state.book;
          if (book != null) return _Chapters(state: state, book: book);
          if (state.failure == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                const Text('ماقدرناش نقرا ملف الأذكار.'),
                FilledButton(
                  onPressed: context.read<AdhkarCubit>().load,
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

class _Chapters extends StatelessWidget {
  const _Chapters({required this.state, required this.book});

  final AdhkarState state;
  final AdhkarBook book;

  @override
  Widget build(BuildContext context) {
    final others = book.others;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: pagePadding(context),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  spacing: 12,
                  children: [
                    _card(Occasion.afterPrayer, height: 150),
                    _row(Occasion.morning, Occasion.evening),
                    _row(Occasion.sleep, Occasion.waking),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              if (others.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'باقي حصن المسلم',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverList.separated(
                  itemCount: others.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final reading = Reading(chapter: others[index]);
                    return ListTile(
                      tileColor: Colors.white,
                      title: Text(reading.title),
                      trailing: Icon(
                        reading.isFinished(state.doneIn(reading))
                            ? Icons.check
                            : Icons.chevron_right,
                        color: AppColors.muted,
                      ),
                      onTap: () => _open(context, reading, state),
                    );
                  },
                ),
              ],
              SliverToBoxAdapter(child: _About(book: book)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(Occasion first, Occasion second) => Row(
    spacing: 12,
    children: [
      Expanded(child: _card(first)),
      Expanded(child: _card(second)),
    ],
  );

  Widget _card(Occasion occasion, {double height = 112}) => _OccasionCard(
    reading: Reading(
      chapter: book.chapter(occasion.chapterId),
      occasion: occasion,
    ),
    occasion: occasion,
    state: state,
    minHeight: height,
  );
}

Future<void> _open(
  BuildContext context,
  Reading reading,
  AdhkarState state,
) async {
  final cubit = context.read<AdhkarCubit>();
  await Navigator.pushNamed(
    context,
    Routes.reading,
    arguments: ReadingArguments(reading, state.doneIn(reading)),
  );
  if (!cubit.isClosed) await cubit.load();
}

class _OccasionCard extends StatelessWidget {
  const _OccasionCard({
    required this.reading,
    required this.occasion,
    required this.state,
    required this.minHeight,
  });

  final Reading reading;
  final Occasion occasion;
  final AdhkarState state;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final isReviewed = reading.chapter.isReviewed;
    final isFinished = reading.isFinished(state.doneIn(reading));
    final color = isReviewed ? occasion.textColor : AppColors.muted;
    return Material(
      color: isReviewed
          ? occasion.color ?? Theme.of(context).colorScheme.primary
          : AppColors.line,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isReviewed ? () => _open(context, reading, state) : null,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  occasion.title,
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 28,
                    height: 1.5,
                    color: color,
                  ),
                ),
              ),
              Text(
                !isReviewed
                    ? 'تحت المراجعة'
                    : isFinished
                    ? 'خلصت النهارده'
                    : occasion.time,
                style: TextStyle(fontSize: 14, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.book});

  final AdhkarBook book;

  @override
  Widget build(BuildContext context) {
    final waiting = book.waitingCount;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        [
          if (waiting > 0)
            'أبواب لسه تحت المراجعة: ${arabicDigits(waiting)}. '
                'كل باب بيفتح بعد مقارنته بالكتاب.',
          'المصدر: ${book.title}، ${book.author}. وقف لله تعالى.',
        ].join('\n\n'),
        style: const TextStyle(fontSize: 14, color: AppColors.muted),
      ),
    );
  }
}
