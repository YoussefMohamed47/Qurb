import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';

/// A chapter that a notification or the Now Bar asked for, with what was said of it today. Each request is
/// a new object, so asking for the same chapter again opens it again.
class ReadingRequest {
  ReadingRequest(this.reading, this.done);

  /// Null when the book cannot be read or has no such chapter. The list of the chapters then says so.
  final Reading? reading;
  final Map<int, int> done;
}

/// Turns what the native side asks for into a chapter to open.
class ReadingRequestCubit extends Cubit<ReadingRequest?> {
  ReadingRequestCubit({
    required this._takeRequest,
    required WatchReadingRequestsUseCase watchRequests,
    required this._getBook,
    required this._getProgress,
  }) : super(null) {
    _requests = watchRequests().listen((_) => check());
  }

  final TakeReadingRequestUseCase _takeRequest;
  final GetAdhkarBookUseCase _getBook;
  final GetAdhkarProgressUseCase _getProgress;
  late final StreamSubscription<void> _requests;

  /// Also called once when the app starts, for the request that started it.
  Future<void> check() async {
    // Without an answer there is no request to show, and the app opens as usual.
    final key = (await _takeRequest()).getOrElse(() => null);
    if (key == null) return;
    final (book, progress) = await (_getBook(), _getProgress()).wait;
    if (isClosed) return;
    final reading = book.fold((_) => null, (value) => value.reading(key));
    final done = progress.getOrElse(() => const {})[key] ?? const {};
    // The after-prayer adhkar come five times a day, so finished ones start again.
    final startsAgain =
        reading?.occasion == Occasion.afterPrayer && reading!.isFinished(done);
    emit(ReadingRequest(reading, startsAgain ? const {} : done));
  }

  @override
  Future<void> close() async {
    await _requests.cancel();
    return super.close();
  }
}
