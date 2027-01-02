/// A hadith that a notification showed. Each request is a new object without equality, so tapping the same
/// notification again opens it again.
class Hadith {
  Hadith({
    required this.text,
    required this.attribution,
    required this.grade,
    required this.withSource,
  });

  final String text;

  /// Who narrated it.
  final String attribution;
  final String grade;

  /// The whole text with its source and grade, for copying and sharing.
  final String withSource;
}
