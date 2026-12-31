import 'dart:io';

import 'package:qurb/features/adhkar/data/adhkar_mapper.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

String readAsset(String path) => File('assets/$path').readAsStringSync();

/// The real book. The tests never carry a text of their own.
AdhkarBook readBook({String reviewed = '[1, 25, 27, 28, 96]'}) => bookFromFiles(
  book: readAsset('adhkar/hisn.json'),
  reviewed: reviewed,
  quran: readAsset('quran/quran-uthmani.txt'),
);
