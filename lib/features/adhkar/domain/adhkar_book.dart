import 'package:freezed_annotation/freezed_annotation.dart';

part 'adhkar_book.freezed.dart';

/// How sure the source is. The weakest footnote of a dhikr decides.
enum Grading {
  /// From the Sahih of al-Bukhari or of Muslim.
  sahihayn,

  /// The footnote says who graded it sahih or hasan.
  graded,

  /// The footnote only points to a book, and Dorar has the verdict: [Dhikr.dorar].
  dorar,

  /// The footnote only points to a book such as Sahih al-Tirmidhi, and Dorar did not confirm it.
  listed,

  /// The footnote says nothing about it.
  none,
}

enum PartKind {
  book,
  quran,

  /// The number of a footnote.
  mark,
}

@freezed
abstract class TextPart with _$TextPart {
  const factory TextPart(PartKind kind, String text) = _TextPart;
}

@freezed
abstract class Dhikr with _$Dhikr {
  const factory Dhikr({
    /// Its number in the book.
    required int id,
    required List<TextPart> parts,
    required List<String> notes,
    required int count,
    required Grading grading,

    /// The verdict of al-Albani and where it is, for [Grading.dorar] only.
    String? dorar,
  }) = _Dhikr;
}

@freezed
abstract class Chapter with _$Chapter {
  const factory Chapter({
    required int id,
    required String title,

    /// What the book prints before the first dhikr. Usually empty.
    required List<TextPart> introParts,
    required List<String> introNotes,
    required List<Dhikr> adhkar,

    /// It matches the approved file, or Youssef has compared it with the book (ADR-0004). Until then its
    /// text is never shown.
    required bool isReviewed,
  }) = _Chapter;
}

@freezed
abstract class AdhkarBook with _$AdhkarBook {
  const factory AdhkarBook({
    required String title,
    required String author,
    required List<Chapter> chapters,
  }) = _AdhkarBook;

  const AdhkarBook._();

  Chapter chapter(int id) => chapters.firstWhere((item) => item.id == id);

  /// The chapter with this [Reading.key], or null if it is not open.
  Reading? reading(String key) {
    final occasion = Occasion.values.asNameMap()[key];
    final id = occasion?.chapterId ?? int.tryParse(key);
    for (final item in chapters) {
      if (item.id == id && item.isReviewed) {
        return Reading(chapter: item, occasion: occasion);
      }
    }
    return null;
  }

  /// The reviewed chapters that have no place at the top of the list.
  List<Chapter> get others => [
    for (final item in chapters)
      if (item.isReviewed &&
          Occasion.values.every((occasion) => occasion.chapterId != item.id))
        item,
  ];

  int get waitingCount => chapters.where((item) => !item.isReviewed).length;
}

/// The chapters at the top of the list. The book has one chapter for the morning and the evening, but
/// each is counted by itself.
enum Occasion {
  afterPrayer(25),
  morning(27),
  evening(27),
  sleep(28),
  waking(1);

  const Occasion(this.chapterId);

  final int chapterId;
}

/// A chapter that is being read. Its progress is saved under [key].
@freezed
abstract class Reading with _$Reading {
  const factory Reading({required Chapter chapter, Occasion? occasion}) =
      _Reading;

  const Reading._();

  String get key => occasion?.name ?? '${chapter.id}';

  /// [done] is how often each dhikr was said today, by its number.
  bool isFinished(Map<int, int> done) =>
      chapter.adhkar.every((dhikr) => (done[dhikr.id] ?? 0) >= dhikr.count);
}
