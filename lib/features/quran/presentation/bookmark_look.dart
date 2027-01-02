import 'package:flutter/material.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';

extension BookmarkLook on BookmarkColor {
  Color get color => switch (this) {
    BookmarkColor.red => AppColors.markRed,
    BookmarkColor.yellow => AppColors.markYellow,
    BookmarkColor.green => AppColors.markGreen,
    BookmarkColor.blue => AppColors.markBlue,
  };

  String get label => switch (this) {
    BookmarkColor.red => 'علامة حمرا',
    BookmarkColor.yellow => 'علامة صفرا',
    BookmarkColor.green => 'علامة خضرا',
    BookmarkColor.blue => 'علامة زرقا',
  };
}
