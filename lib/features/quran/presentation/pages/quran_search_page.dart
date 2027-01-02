import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';
import 'package:qurb/features/quran/presentation/ayah_name.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/search_cubit.dart';

/// Finds words in the Quran. A tap on an ayah opens its page with the ayah in another colour.
class QuranSearchPage extends StatefulWidget {
  const QuranSearchPage({super.key});

  @override
  State<QuranSearchPage> createState() => _QuranSearchPageState();
}

class _QuranSearchPageState extends State<QuranSearchPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    context.read<SearchCubit>().search('');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: TextField(
        controller: _text,
        autofocus: true,
        textInputAction: TextInputAction.search,
        cursorColor: Colors.white,
        style: const TextStyle(fontSize: 18, color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'ابحث في القرآن',
          hintStyle: TextStyle(color: Colors.white70),
          border: InputBorder.none,
        ),
        onChanged: context.read<SearchCubit>().search,
      ),
      actions: [
        IconButton(
          tooltip: 'امسح',
          icon: const Icon(Icons.close),
          onPressed: _clear,
        ),
      ],
    ),
    body: BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) => switch (state) {
        SearchIdle() => const _Message('اكتب كلمة أو جزء من آية.'),
        SearchLoading() => const Center(child: CircularProgressIndicator()),
        SearchDone(matches: []) => const _Message('مفيش آية فيها الكلام ده.'),
        SearchDone(:final matches) => _Results(matches),
        SearchFailed() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('ماقدرناش نقرا نص القرآن.'),
              FilledButton(
                onPressed: context.read<SearchCubit>().retry,
                child: const Text('حاول تاني'),
              ),
            ],
          ),
        ),
      },
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(text, style: const TextStyle(color: AppColors.muted)),
  );
}

class _Results extends StatelessWidget {
  const _Results(this.matches);

  final List<AyahMatch> matches;

  @override
  Widget build(BuildContext context) {
    final mushaf = context.read<MushafCubit>().state.mushaf!;
    return ListView.separated(
      // New results start at the top.
      key: ObjectKey(matches),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: pagePadding(context),
      itemCount: matches.length + 1,
      separatorBuilder: (_, index) =>
          index == 0 ? const SizedBox(height: 8) : const Divider(),
      itemBuilder: (_, index) => index == 0
          ? Text(
              'عدد الآيات: ${arabicDigits(matches.length)}',
              style: const TextStyle(color: AppColors.muted),
            )
          : _Result(match: matches[index - 1], mushaf: mushaf),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.match, required this.mushaf});

  final AyahMatch match;
  final Mushaf mushaf;

  @override
  Widget build(BuildContext context) {
    final (:ayah, :start, :end) = match;
    final (surah: surah, ayah: number) = ayah.ref;
    final page = mushaf.pageOf(ayah.ref);
    return ListTile(
      tileColor: Colors.white,
      // A pause mark can rise above the first line.
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      title: ayah.isSettled
          ? Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: ayah.text.substring(0, start)),
                  TextSpan(
                    text: ayah.text.substring(start, end),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  TextSpan(text: ayah.text.substring(end)),
                ],
              ),
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontWeight: FontWeight.w700,
                fontSize: 21,
                height: 1.9,
              ),
            )
          : const Text('افتح الصفحة عشان تقرا الآية.'),
      subtitle: Text(
        '${mushaf.nameOf(surah, number)}'
        '${page == null ? '' : '، صفحة ${arabicDigits(page)}'}',
      ),
      onTap: page == null
          ? null
          : () {
              final cubit = context.read<MushafCubit>()
                ..open(page, found: ayah.ref);
              Navigator.pushNamed(context, Routes.mushaf, arguments: cubit);
            },
    );
  }
}
