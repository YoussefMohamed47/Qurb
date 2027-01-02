import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_state.dart';
import 'package:qurb/features/quran/presentation/ayah_name.dart';
import 'package:qurb/features/quran/presentation/widgets/bookmark_row.dart';
import 'package:qurb/features/quran/presentation/widgets/mushaf_sheet.dart';
import 'package:qurb/features/quran/presentation/widgets/tafsir_books.dart';

/// Opens the tafsir of [ayah], or of the whole [page] without one, over the Mushaf.
Future<void> showTafsir(
  BuildContext context, {
  required Mushaf mushaf,
  required MushafPage page,
  required AyahRef? ayah,
  required MushafColors colors,
}) {
  final bookmarks = context.read<BookmarksCubit>();
  final cubit = context.read<TafsirCubit>()
    ..open(ayah == null ? page.ayat : {ayah});
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: colors.ground,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: bookmarks),
      ],
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: ayah == null ? .9 : .6,
        maxChildSize: .95,
        builder: (_, controller) => _TafsirSheet(
          mushaf: mushaf,
          page: page,
          ayah: ayah,
          colors: colors,
          controller: controller,
        ),
      ),
    ),
  );
}

class _TafsirSheet extends StatefulWidget {
  const _TafsirSheet({
    required this.mushaf,
    required this.page,
    required this.ayah,
    required this.colors,
    required this.controller,
  });

  final Mushaf mushaf;
  final MushafPage page;
  final AyahRef? ayah;
  final MushafColors colors;
  final ScrollController controller;

  @override
  State<_TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<_TafsirSheet> {
  /// Android gives the clipboard and the share list about 1 MB, and some apps take much less.
  static const _longestShared = 100000;

  bool _showsBooks = false;

  /// The text with its title and source, or null with a message when it is too long for other apps.
  String? _text(Toast toast, TafsirState state) {
    final ayah = widget.ayah;
    final text = tafsirAsText(
      state.book,
      state.readings!,
      title: ayah == null
          ? 'التفسير (${state.book.title}) من صفحة رقم '
                '${arabicDigits(widget.page.number)} من المصحف الشريف :'
          : '${state.book.title}، ${_nameOf(ayah, state.readings!)}',
    );
    if (text.length <= _longestShared) return text;
    toast.error('النص طويل أوي على النسخ والمشاركة مرة واحدة.');
    return null;
  }

  String _nameOf(AyahRef ayah, List<TafsirReading> readings) {
    final entry = readings.firstOrNull?.text.entry;
    return widget.mushaf.nameOf(
      ayah.surah,
      entry?.first ?? ayah.ayah,
      entry?.last ?? ayah.ayah,
    );
  }

  Future<void> _copy(TafsirState state) async {
    final toast = Toast.of(context);
    final text = _text(toast, state);
    if (text == null) return;
    await Clipboard.setData(ClipboardData(text: text));
    toast.success('التفسير اتنسخ.');
  }

  Future<void> _share(TafsirState state) async {
    final toast = Toast.of(context);
    final cubit = context.read<TafsirCubit>();
    final text = _text(toast, state);
    if (text == null) return;
    if (!await cubit.share(text)) {
      toast.error('المشاركة ما فتحتش. جرّب تاني.');
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<TafsirCubit, TafsirState>(
    buildWhen: (previous, current) =>
        previous.book != current.book ||
        previous.readings != current.readings ||
        previous.failure != current.failure,
    builder: (context, state) => Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
          child: Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: widget.colors.ink,
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                iconAlignment: IconAlignment.end,
                icon: Icon(_showsBooks ? Icons.expand_less : Icons.expand_more),
                label: Text(state.book.title),
                onPressed: () => setState(() => _showsBooks = !_showsBooks),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'نسخ',
                color: widget.colors.ink,
                disabledColor: widget.colors.line,
                icon: const Icon(Icons.copy),
                onPressed: state.readings == null ? null : () => _copy(state),
              ),
              IconButton(
                tooltip: 'مشاركة',
                color: widget.colors.ink,
                disabledColor: widget.colors.line,
                icon: const Icon(Icons.share_outlined),
                onPressed: state.readings == null ? null : () => _share(state),
              ),
            ],
          ),
        ),
        if (widget.ayah case final ayah?)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 20),
            child: BookmarkRow(ayah: ayah, colors: widget.colors),
          ),
        Expanded(
          child: _showsBooks
              ? TafsirBooks(
                  colors: widget.colors,
                  controller: widget.controller,
                  onChosen: () => setState(() => _showsBooks = false),
                )
              : _content(context, state),
        ),
      ],
    ),
  );

  Widget _content(BuildContext context, TafsirState state) {
    final colors = widget.colors;
    final readings = state.readings;
    if (readings != null) return _readings(context, state.book, readings);
    if (state.failure == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(
            'ماقدرناش نقرا ملف التفسير.',
            style: TextStyle(color: colors.ink),
          ),
          FilledButton(
            onPressed: context.read<TafsirCubit>().read,
            child: const Text('حاول تاني'),
          ),
          if (state.book != TafsirBook.muyassar) _DownloadAgain(colors),
        ],
      ),
    );
  }

  Widget _readings(
    BuildContext context,
    TafsirBook book,
    List<TafsirReading> readings,
  ) {
    final muted = TextStyle(fontSize: 13, color: widget.colors.muted);
    return ListView.separated(
      // A new book starts at its top.
      key: ValueKey(book),
      controller: widget.controller,
      padding: pagePadding(context).copyWith(top: 8),
      itemCount: readings.length + 1,
      separatorBuilder: (_, index) => index == readings.length - 1
          ? const SizedBox(height: 24)
          : readings[index + 1].ayat.isEmpty
          ? const SizedBox(height: 16)
          : Divider(height: 33, color: widget.colors.line),
      itemBuilder: (_, index) {
        if (index < readings.length) {
          return _Reading(
            reading: readings[index],
            mushaf: widget.mushaf,
            page: widget.page,
            colors: widget.colors,
          );
        }
        return Text(
          [
            'المصدر: ${book.source}',
            if (book != TafsirBook.muyassar)
              'النص بصفحات الكتاب المطبوع، فممكن يبدأ بآخر الكلام عن الآية اللي '
                  'قبلها.',
          ].join('\n'),
          style: muted,
        );
      },
    );
  }
}

/// For a downloaded book that cannot be read.
class _DownloadAgain extends StatelessWidget {
  const _DownloadAgain(this.colors);

  final MushafColors colors;

  @override
  Widget build(BuildContext context) => BlocBuilder<TafsirCubit, TafsirState>(
    builder: (context, state) => Column(
      spacing: 12,
      children: [
        OutlinedButton(
          onPressed: state.downloading == null
              ? context.read<TafsirCubit>().downloadAgain
              : null,
          child: Text(
            state.downloading == state.book
                ? downloadProgress(state)
                : 'نزّله من الأول',
          ),
        ),
        if (state.downloadFailure case final failure?)
          Text(
            downloadMessage(failure),
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.ink),
          ),
      ],
    ),
  );
}

/// The ayat as they are in the Mushaf, then the text about them.
class _Reading extends StatelessWidget {
  const _Reading({
    required this.reading,
    required this.mushaf,
    required this.page,
    required this.colors,
  });

  final TafsirReading reading;
  final Mushaf mushaf;
  final MushafPage page;
  final MushafColors colors;

  @override
  Widget build(BuildContext context) {
    final (:ayat, :text) = reading;
    final muted = TextStyle(fontSize: 14, color: colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (ayat.isNotEmpty) ...[
          Text(
            mushaf.nameOf(
              ayat.first.surah,
              text.entry?.first ?? ayat.first.ayah,
              text.entry?.last ?? ayat.last.ayah,
            ),
            style: muted,
          ),
          // The words are signs of a font, which a screen reader cannot say.
          ExcludeSemantics(
            child: Wrap(
              textDirection: TextDirection.rtl,
              spacing: 4,
              children: [
                for (final ayah in ayat)
                  for (final word in page.wordsOf(ayah))
                    MushafWord(
                      word,
                      page: page.number,
                      size: 25,
                      color: colors.ink,
                    ),
              ],
            ),
          ),
        ],
        Text.rich(
          TextSpan(children: text.body.map(_span).toList()),
          style: TextStyle(fontSize: 17, height: 1.9, color: colors.ink),
        ),
        if (text.notes.isNotEmpty)
          Text.rich(
            TextSpan(children: text.notes.map(_span).toList()),
            style: TextStyle(fontSize: 13, height: 1.7, color: colors.muted),
          ),
        if (text.page case final page?)
          Text(
            [
              if (text.volume case final volume?)
                'الجزء ${arabicDigits(volume)}',
              'صفحة ${arabicDigits(page)}',
            ].join('، '),
            style: muted.copyWith(fontSize: 13),
          ),
      ],
    );
  }

  TextSpan _span(TafsirPart part) => TextSpan(
    text: part.text,
    style: switch (part.style) {
      TafsirStyle.plain => null,
      TafsirStyle.quranFont => TextStyle(
        fontFamily: AppFonts.quranQuote,
        fontFamilyFallback: const [AppFonts.body],
        fontSize: 20,
        color: colors.chosen,
      ),
      TafsirStyle.ayah => TextStyle(color: colors.chosen),
      TafsirStyle.bold => const TextStyle(fontWeight: FontWeight.w600),
      TafsirStyle.verse => TextStyle(color: colors.muted),
    },
  );
}
