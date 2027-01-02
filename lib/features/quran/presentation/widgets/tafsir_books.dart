import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_state.dart';

/// The list of the tafsirs, to choose one or to download it. [onChosen] is called when one is shown.
class TafsirBooks extends StatelessWidget {
  const TafsirBooks({
    required this.colors,
    required this.controller,
    required this.onChosen,
    super.key,
  });

  final MushafColors colors;
  final ScrollController controller;
  final VoidCallback onChosen;

  Future<void> _choose(BuildContext context, TafsirBook book) async {
    final cubit = context.read<TafsirCubit>();
    await cubit.choose(book);
    if (context.mounted && cubit.state.book == book) onChosen();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<TafsirCubit, TafsirState>(
    builder: (context, state) => ListView(
      controller: controller,
      padding: EdgeInsets.only(bottom: pagePadding(context).bottom),
      children: [
        if (state.installed.length < TafsirBook.values.length)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'التحميل بينزّل التفسير كامل للمصحف كله مرة واحدة، وبعدها يشتغل '
              'من غير نت.',
              style: TextStyle(fontSize: 14, color: colors.muted),
            ),
          ),
        if (state.downloadFailure case final failure?)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              downloadMessage(failure),
              style: TextStyle(color: colors.ink),
            ),
          ),
        for (final book in TafsirBook.values)
          ListTile(
            title: Text(book.title, style: TextStyle(color: colors.ink)),
            subtitle: Text(
              _details(state, book),
              style: TextStyle(color: colors.muted),
            ),
            trailing: _sign(state, book),
            enabled:
                state.installed.contains(book) || state.downloading == null,
            onTap: () => _choose(context, book),
          ),
      ],
    ),
  );

  String _details(TafsirState state, TafsirBook book) {
    if (state.downloading == book) {
      return downloadProgress(state);
    }
    if (state.installed.contains(book)) return 'موجود على الموبايل';
    return 'محتاج نت، حوالي ${arabicDigits(book.megabytes)} ميجا';
  }

  Widget? _sign(TafsirState state, TafsirBook book) {
    if (state.downloading == book) {
      // After the last byte the text is still being prepared.
      final value = state.progress < 1 ? state.progress : null;
      return SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(value: value, strokeWidth: 3),
      );
    }
    if (state.book == book) return Icon(Icons.check, color: colors.chosen);
    if (state.installed.contains(book)) return null;
    return Icon(Icons.download_outlined, color: colors.ink);
  }
}

String downloadProgress(TafsirState state) => state.progress < 1
    ? 'بيتحمّل: ${arabicDigits((state.progress * 100).floor())}٪'
    : 'نزل، وبيتجهّز';

String downloadMessage(Failure failure) => switch (failure) {
  NetworkFailure() => 'التحميل ما كملش. اتأكد من النت وجرّب تاني.',
  StorageFailure() => 'ماقدرناش نحفظ التفسير. اتأكد إن فيه مساحة فاضية.',
  ContentFailure() ||
  NativeFailure() => 'الملف اللي نزل مش سليم، فماحفظناهوش. جرّب تاني.',
};
