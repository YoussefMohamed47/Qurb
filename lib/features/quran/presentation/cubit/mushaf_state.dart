import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';

part 'mushaf_state.freezed.dart';

/// Loading while [mushaf] and [failure] are null.
@freezed
abstract class MushafState with _$MushafState {
  const factory MushafState({
    Mushaf? mushaf,

    /// The open page. Before one was opened, the same as [lastRead].
    int? page,

    /// Where the user stopped. Null before the first page was opened.
    int? lastRead,

    /// The ayah of the open page that was opened from the search or from a bookmark.
    AyahRef? found,

    @Default(true) bool isDark,

    /// The pages whose font is ready.
    @Default({}) Set<int> ready,

    /// The pages whose font could not be read.
    @Default({}) Set<int> broken,

    /// The Mushaf could not be read, or with a [mushaf], the place or the colour could not be
    /// read or saved.
    Failure? failure,
  }) = _MushafState;

  const MushafState._();

  /// The fonts that [page] is drawn with.
  Set<int> fontsOf(MushafPage page) => {
    page.number,
    if (page.hasBasmala) Mushaf.basmalaPage,
  };

  bool isReady(MushafPage page) => ready.containsAll(fontsOf(page));

  bool isBroken(MushafPage page) => fontsOf(page).any(broken.contains);
}
