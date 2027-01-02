import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/presentation/bookmark_look.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_state.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_state.dart';
import 'package:qurb/features/quran/presentation/widgets/mushaf_sheet.dart';
import 'package:qurb/features/quran/presentation/widgets/page_number.dart';
import 'package:qurb/features/quran/presentation/widgets/tafsir_books.dart';
import 'package:qurb/features/quran/presentation/widgets/tafsir_sheet.dart';

/// Reading, page after page, with nothing else on the screen. A tap shows the phone's status bar and the
/// buttons. [MushafCubit.open] must be called before it is shown.
class MushafReadingPage extends StatefulWidget {
  const MushafReadingPage({this.takePicture = pngOf, super.key});

  /// Another one in a test, because a picture hardly ever fails.
  final Future<Uint8List> Function(RenderRepaintBoundary, double) takePicture;

  @override
  State<MushafReadingPage> createState() => _MushafReadingPageState();
}

class _MushafReadingPageState extends State<MushafReadingPage> {
  late final Mushaf _mushaf;
  late final PageController _controller;
  final _picture = GlobalKey();
  bool _showsBar = false;
  AyahRef? _chosen;

  /// While the picture is made, the bookmarks and the found ayah are left out of it.
  bool _isPicture = false;

  /// The height of the status bar, kept while it is hidden. So the page does not move when it comes and
  /// goes, and the camera never covers a word.
  double _top = 0;

  @override
  void initState() {
    super.initState();
    final state = context.read<MushafCubit>().state;
    _mushaf = state.mushaf!;
    _controller = PageController(initialPage: state.page! - 1);
    _showStatusBar(false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _top = max(_top, MediaQuery.viewPaddingOf(context).top);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller.dispose();
    super.dispose();
  }

  /// The navigation bar stays, or going back would need two swipes.
  void _showStatusBar(bool isShown) => SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: isShown ? SystemUiOverlay.values : [SystemUiOverlay.bottom],
  );

  void _toggleBar() {
    setState(() => _showsBar = !_showsBar);
    _showStatusBar(_showsBar);
  }

  /// The tafsir of [ayah], or of the whole open page without one.
  Future<void> _showTafsir([AyahRef? ayah]) async {
    final state = context.read<MushafCubit>().state;
    setState(() => _chosen = ayah);
    await showTafsir(
      context,
      mushaf: _mushaf,
      page: _mushaf.page(state.page!),
      ayah: ayah,
      colors: MushafColors.of(isDark: state.isDark),
    );
    if (mounted) setState(() => _chosen = null);
  }

  void _sayNotSaved(BuildContext context, Object _) =>
      Toast.of(context).error('ماقدرناش نحفظ آخر تغيير.');

  /// Shares the page as it is on the screen, without the status bar and the buttons.
  Future<void> _share({required bool withText}) async {
    final toast = Toast.of(context);
    final cubit = context.read<MushafCubit>();
    final boundary =
        _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    // Kept, because the user can turn the page meanwhile.
    final page = cubit.state.page!;
    Uint8List? png;
    setState(() => _isPicture = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      png = await widget.takePicture(boundary, ratio);
    } catch (error) {
      // For example, the phone has no memory left for the picture.
      debugPrint('The picture of the page cannot be made: $error');
    } finally {
      if (mounted) setState(() => _isPicture = false);
    }
    if (png == null || !await cubit.share(page, png, withText: withText)) {
      toast.error('المشاركة ما فتحتش. جرّب تاني.');
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<MushafCubit, MushafState>(
        listenWhen: (previous, current) =>
            previous.failure == null && current.failure != null,
        listener: _sayNotSaved,
      ),
      BlocListener<BookmarksCubit, BookmarksState>(
        listenWhen: (previous, current) =>
            previous.failure == null && current.failure != null,
        listener: _sayNotSaved,
      ),
      BlocListener<TafsirCubit, TafsirState>(
        listenWhen: (previous, current) =>
            previous.choiceFailure == null && current.choiceFailure != null,
        listener: _sayNotSaved,
      ),
      // The sheet can be closed while a tafsir is downloaded.
      BlocListener<TafsirCubit, TafsirState>(
        listenWhen: (previous, current) =>
            previous.downloadFailure == null && current.downloadFailure != null,
        listener: (context, state) =>
            Toast.of(context).error(downloadMessage(state.downloadFailure!)),
      ),
    ],
    child: BlocSelector<MushafCubit, MushafState, bool>(
      selector: (state) => state.isDark,
      builder: (context, isDark) {
        final colors = MushafColors.of(isDark: isDark);
        final style = isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: style.copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: colors.ground,
            body: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggleBar,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: _top,
                      bottom: MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: RepaintBoundary(
                      key: _picture,
                      child: ColoredBox(
                        color: colors.ground,
                        child: PageView.builder(
                          controller: _controller,
                          itemCount: _mushaf.pages.length,
                          onPageChanged: (index) =>
                              context.read<MushafCubit>().open(index + 1),
                          itemBuilder: (_, index) => _Page(
                            mushaf: _mushaf,
                            page: _mushaf.page(index + 1),
                            colors: colors,
                            chosen: _chosen,
                            isPicture: _isPicture,
                            onChosen: _showTafsir,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_showsBar)
                  _Bar(
                    top: _top,
                    isDark: isDark,
                    colors: colors,
                    onShare: (withText) => _share(withText: withText),
                    onTafsir: _showTafsir,
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// What [boundary] shows, as a PNG file.
Future<Uint8List> pngOf(RenderRepaintBoundary boundary, double ratio) async {
  final image = await boundary.toImage(pixelRatio: ratio);
  try {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Back, the tafsir of the page, sharing it, and the light or dark page.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.top,
    required this.isDark,
    required this.colors,
    required this.onShare,
    required this.onTafsir,
  });

  final double top;
  final bool isDark;
  final MushafColors colors;

  /// Gets whether the text of the wird goes with the picture.
  final ValueChanged<bool> onShare;
  final VoidCallback onTafsir;

  @override
  Widget build(BuildContext context) => Material(
    color: colors.ground,
    shape: Border(bottom: BorderSide(color: colors.line)),
    child: Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        children: [
          BackButton(color: colors.ink),
          const Spacer(),
          BlocSelector<MushafCubit, MushafState, bool>(
            selector: (state) => state.isReady(state.mushaf!.page(state.page!)),
            builder: (context, isReady) => Row(
              children: [
                IconButton(
                  tooltip: 'تفسير الصفحة',
                  color: colors.ink,
                  disabledColor: colors.line,
                  icon: const Icon(Icons.library_books_outlined),
                  onPressed: isReady ? onTafsir : null,
                ),
                PopupMenuButton<bool>(
                  tooltip: 'مشاركة الصفحة',
                  enabled: isReady,
                  icon: Icon(
                    Icons.share_outlined,
                    color: isReady ? colors.ink : colors.line,
                  ),
                  onSelected: onShare,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: false, child: Text('الصورة بس')),
                    PopupMenuItem(
                      value: true,
                      child: Text('الصورة مع نص الورد'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isDark ? 'صفحة فاتحة' : 'صفحة غامقة',
            color: colors.ink,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => context.read<MushafCubit>().setDark(!isDark),
          ),
        ],
      ),
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page({
    required this.mushaf,
    required this.page,
    required this.colors,
    required this.chosen,
    required this.isPicture,
    required this.onChosen,
  });

  final Mushaf mushaf;
  final MushafPage page;
  final MushafColors colors;
  final AyahRef? chosen;
  final bool isPicture;
  final ValueChanged<AyahRef> onChosen;

  @override
  Widget build(BuildContext context) {
    final juz = mushaf.juzOf(page.number).number;
    final style = TextStyle(fontSize: 14, color: colors.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الجزء ${arabicOrdinal(juz)}', style: style),
                Text(mushaf.surah(page.firstAyah.surah).name, style: style),
              ],
            ),
          ),
          Expanded(
            child:
                BlocSelector<
                  MushafCubit,
                  MushafState,
                  ({bool isReady, bool isBroken, AyahRef? found})
                >(
                  selector: (state) => (
                    isReady: state.isReady(page),
                    isBroken: state.isBroken(page),
                    found: state.found,
                  ),
                  builder: (context, font) => switch (font) {
                    (isReady: true, isBroken: _, :final found) => Center(
                      child: BlocBuilder<BookmarksCubit, BookmarksState>(
                        buildWhen: (previous, current) =>
                            previous.bookmarks != current.bookmarks,
                        builder: (_, state) => MushafSheet(
                          mushaf: mushaf,
                          page: page,
                          colors: colors,
                          chosen: isPicture ? null : chosen ?? found,
                          marks: {
                            if (!isPicture)
                              for (final mark
                                  in state.bookmarks ?? const <Bookmark>[])
                                mark.ayah: mark.color.color,
                          },
                          onChosen: onChosen,
                        ),
                      ),
                    ),
                    (isReady: _, isBroken: true, found: _) => _Broken(
                      page,
                      colors,
                    ),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
                ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: PageNumber(page.number, colors: colors),
            ),
          ),
        ],
      ),
    );
  }
}

class _Broken extends StatelessWidget {
  const _Broken(this.page, this.colors);

  final MushafPage page;
  final MushafColors colors;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text('ماقدرناش نفتح الصفحة دي.', style: TextStyle(color: colors.ink)),
        FilledButton(
          onPressed: () => context.read<MushafCubit>().retry(page),
          child: const Text('حاول تاني'),
        ),
      ],
    ),
  );
}
