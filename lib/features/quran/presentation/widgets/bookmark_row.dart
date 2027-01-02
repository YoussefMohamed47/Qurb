import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/presentation/bookmark_look.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';

/// The colours to mark [ayah] with. A tap on the colour that it has removes it.
class BookmarkRow extends StatelessWidget {
  const BookmarkRow({required this.ayah, required this.colors, super.key});

  final AyahRef ayah;
  final MushafColors colors;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<BookmarksCubit, BookmarksState, BookmarkColor?>(
        selector: (state) => state.colorOf(ayah),
        builder: (context, current) => Row(
          children: [
            Text(
              'علّم الآية',
              style: TextStyle(fontSize: 14, color: colors.muted),
            ),
            const SizedBox(width: 8),
            for (final mark in BookmarkColor.values)
              IconButton(
                tooltip: mark.label,
                isSelected: mark == current,
                color: mark.color,
                icon: const Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark, color: mark.color),
                onPressed: () {
                  final cubit = context.read<BookmarksCubit>();
                  mark == current ? cubit.remove(ayah) : cubit.mark(ayah, mark);
                },
              ),
          ],
        ),
      );
}
