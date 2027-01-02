import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';
import 'package:qurb/features/quran/domain/quran_use_cases.dart';

sealed class SearchState {
  const SearchState();
}

/// Not enough letters were typed yet.
class SearchIdle extends SearchState {
  const SearchIdle();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchDone extends SearchState {
  const SearchDone(this.matches);

  final List<AyahMatch> matches;
}

/// The text of the Quran could not be read.
class SearchFailed extends SearchState {
  const SearchFailed();
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._search, {this._pause = const Duration(milliseconds: 250)})
    : super(const SearchIdle());

  final SearchQuranUseCase _search;

  /// How long the typing stops before the whole Quran is searched.
  final Duration _pause;
  String _query = '';

  Future<void> search(String query) async {
    _query = query;
    if (!QuranSearch.isLongEnough(query)) return emit(const SearchIdle());
    if (state is! SearchDone) emit(const SearchLoading());
    await Future<void>.delayed(_pause);
    if (isClosed || query != _query) return;
    final result = await _search(query);
    // Another letter was typed meanwhile.
    if (isClosed || query != _query) return;
    emit(result.fold((_) => const SearchFailed(), SearchDone.new));
  }

  Future<void> retry() => search(_query);
}
