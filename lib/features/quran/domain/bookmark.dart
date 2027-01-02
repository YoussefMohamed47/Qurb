import 'package:qurb/features/quran/domain/mushaf.dart';

enum BookmarkColor { red, yellow, green, blue }

/// An ayah that the user marked. An ayah has one colour at most.
typedef Bookmark = ({AyahRef ayah, BookmarkColor color});
