import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/presentation/ayah_name.dart';
import 'package:qurb/features/quran/presentation/bookmark_look.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_state.dart';
import 'package:qurb/features/quran/presentation/widgets/go_to_page_dialog.dart';

/// The surahs and the thirty parts, and the place where the user stopped.
class QuranPage extends StatelessWidget {
  const QuranPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('القرآن'),
      actions: [
        BlocSelector<MushafCubit, MushafState, Mushaf?>(
          selector: (state) => state.mushaf,
          builder: (context, mushaf) => Row(
            children: [
              IconButton(
                tooltip: 'ابحث في القرآن',
                icon: const Icon(Icons.search),
                onPressed: mushaf == null
                    ? null
                    : () => Navigator.pushNamed(
                        context,
                        Routes.quranSearch,
                        arguments: context.read<MushafCubit>(),
                      ),
              ),
              IconButton(
                tooltip: 'روح لصفحة',
                icon: const Icon(Icons.find_in_page_outlined),
                onPressed: mushaf == null
                    ? null
                    : () => _goToPage(context, mushaf.pages.length),
              ),
            ],
          ),
        ),
      ],
    ),
    body: BlocConsumer<MushafCubit, MushafState>(
      // While a page is open, that page says it.
      listenWhen: (previous, current) =>
          previous.mushaf == null &&
          current.mushaf != null &&
          current.failure != null,
      listener: (context, _) =>
          Toast.of(context).error('ماقدرناش نقرا آخر مكان أو لون اخترته.'),
      buildWhen: (previous, current) =>
          previous.mushaf != current.mushaf ||
          previous.lastRead != current.lastRead ||
          previous.failure != current.failure,
      builder: (context, state) {
        final mushaf = state.mushaf;
        if (mushaf != null) {
          return _Contents(mushaf: mushaf, page: state.lastRead);
        }
        if (state.failure == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('ماقدرناش نقرا ملفات المصحف.'),
              FilledButton(
                onPressed: context.read<MushafCubit>().load,
                child: const Text('حاول تاني'),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Future<void> _goToPage(BuildContext context, int pageCount) async {
  final page = await showDialog<int>(
    context: context,
    builder: (_) => GoToPageDialog(pageCount: pageCount),
  );
  if (page != null && context.mounted) _open(context, page);
}

void _open(BuildContext context, int page, {AyahRef? found}) {
  final cubit = context.read<MushafCubit>()..open(page, found: found);
  Navigator.pushNamed(context, Routes.mushaf, arguments: cubit);
}

enum _Tab { surahs, juz, bookmarks }

class _Contents extends StatefulWidget {
  const _Contents({required this.mushaf, required this.page});

  final Mushaf mushaf;
  final int? page;

  @override
  State<_Contents> createState() => _ContentsState();
}

class _ContentsState extends State<_Contents> {
  _Tab _tab = _Tab.surahs;

  @override
  Widget build(BuildContext context) => _tab == _Tab.bookmarks
      ? BlocBuilder<BookmarksCubit, BookmarksState>(builder: _bookmarks)
      : _list(context);

  Widget _list(BuildContext context) {
    final mushaf = widget.mushaf;
    final showsJuz = _tab == _Tab.juz;
    return ListView.separated(
      padding: pagePadding(context),
      itemCount: (showsJuz ? mushaf.juz.length : mushaf.surahs.length) + 1,
      separatorBuilder: (_, index) =>
          index == 0 ? const SizedBox(height: 16) : const Divider(),
      itemBuilder: (context, index) {
        if (index == 0) return _header(mushaf);
        if (showsJuz) {
          final juz = mushaf.juz[index - 1];
          return _Entry(
            number: juz.number,
            title: 'الجزء ${arabicDigits(juz.number)}',
            details: mushaf.surah(juz.start.surah).name,
            page: juz.page,
          );
        }
        final surah = mushaf.surahs[index - 1];
        return _Entry(
          number: surah.number,
          title: surah.name,
          details:
              '${_ayat(surah.ayatCount)}، '
              '${surah.isMeccan ? 'مكية' : 'مدنية'}',
          page: surah.page,
        );
      },
    );
  }

  Widget _bookmarks(BuildContext context, BookmarksState state) {
    final bookmarks = state.bookmarks;
    return ListView(
      padding: pagePadding(context),
      children: [
        _header(widget.mushaf),
        const SizedBox(height: 16),
        if (state.failure != null) ...[
          const _Note('ماقدرناش نقرا العلامات أو نحفظها.'),
          Center(
            child: FilledButton(
              onPressed: context.read<BookmarksCubit>().load,
              child: const Text('حاول تاني'),
            ),
          ),
        ] else if (bookmarks == null)
          const Center(child: CircularProgressIndicator())
        else if (bookmarks.isEmpty)
          const _Note('مفيش علامات. دوس مطوّلًا على أي آية واختار لون.'),
        for (final bookmark in bookmarks ?? const <Bookmark>[])
          _BookmarkEntry(bookmark, mushaf: widget.mushaf),
      ],
    );
  }

  Widget _header(Mushaf mushaf) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      _Continue(mushaf: mushaf, page: widget.page),
      SegmentedButton<_Tab>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: _Tab.surahs, label: Text('السور')),
          ButtonSegment(value: _Tab.juz, label: Text('الأجزاء')),
          ButtonSegment(value: _Tab.bookmarks, label: Text('العلامات')),
        ],
        selected: {_tab},
        onSelectionChanged: (selected) =>
            setState(() => _tab = selected.single),
      ),
    ],
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.muted),
    ),
  );
}

class _BookmarkEntry extends StatelessWidget {
  const _BookmarkEntry(this.bookmark, {required this.mushaf});

  final Bookmark bookmark;
  final Mushaf mushaf;

  @override
  Widget build(BuildContext context) {
    final (:ayah, :color) = bookmark;
    final page = mushaf.pageOf(ayah);
    return ListTile(
      tileColor: Colors.white,
      leading: Icon(
        Icons.bookmark,
        color: color.color,
        semanticLabel: color.label,
      ),
      title: Text(mushaf.nameOf(ayah.surah, ayah.ayah)),
      subtitle: page == null ? null : Text('صفحة ${arabicDigits(page)}'),
      trailing: IconButton(
        tooltip: 'شيل العلامة',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => context.read<BookmarksCubit>().remove(ayah),
      ),
      onTap: page == null ? null : () => _open(context, page, found: ayah),
    );
  }
}

/// From 3 to 10 the word is plural, above that it is singular.
String _ayat(int count) =>
    '${arabicDigits(count)} ${count <= 10 ? 'آيات' : 'آية'}';

class _Continue extends StatelessWidget {
  const _Continue({required this.mushaf, required this.page});

  final Mushaf mushaf;
  final int? page;

  @override
  Widget build(BuildContext context) {
    final page = this.page;
    final surah = mushaf.surah(mushaf.page(page ?? 1).firstAyah.surah);
    const color = Colors.white;
    return Material(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, page ?? 1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      page == null ? 'ابدأ القراءة' : 'أكمل من حيث وقفت',
                      style: const TextStyle(fontSize: 15, color: color),
                    ),
                    Text(
                      surah.name,
                      style: const TextStyle(
                        fontFamily: AppFonts.display,
                        fontWeight: FontWeight.w700,
                        fontSize: 36,
                        height: 1.5,
                        color: color,
                      ),
                    ),
                    Text(
                      'صفحة ${arabicDigits(page ?? 1)}',
                      style: const TextStyle(fontSize: 15, color: color),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.menu_book, size: 40, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.number,
    required this.title,
    required this.details,
    required this.page,
  });

  final int number;
  final String title;
  final String details;
  final int page;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return ListTile(
      tileColor: Colors.white,
      leading: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          arabicDigits(number),
          style: TextStyle(fontWeight: FontWeight.w600, color: accent),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          fontSize: 22,
        ),
      ),
      subtitle: Text(details),
      trailing: Text(
        'ص ${arabicDigits(page)}',
        style: const TextStyle(fontSize: 14, color: AppColors.muted),
      ),
      onTap: () => _open(context, page),
    );
  }
}
