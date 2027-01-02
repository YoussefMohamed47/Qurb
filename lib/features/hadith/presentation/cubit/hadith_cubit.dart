import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';
import 'package:qurb/features/hadith/domain/hadith_use_cases.dart';

/// The hadith of the notification that was tapped last. Null until then.
class HadithCubit extends Cubit<Hadith?> {
  HadithCubit({
    required this._takeRequest,
    required WatchHadithRequestsUseCase watchRequests,
    required this._share,
  }) : super(null) {
    _requests = watchRequests().listen((_) => check());
  }

  final TakeHadithRequestUseCase _takeRequest;
  final ShareHadithUseCase _share;
  late final StreamSubscription<void> _requests;

  /// Also called once when the app starts, for the request that started it.
  Future<void> check() async {
    // Without an answer there is nothing to show, and the app opens as usual.
    final hadith = (await _takeRequest()).getOrElse(() => null);
    if (hadith != null && !isClosed) emit(hadith);
  }

  /// False when the phone could not open its list of apps.
  Future<bool> share(Hadith hadith) async => (await _share(hadith)).isRight();

  @override
  Future<void> close() async {
    await _requests.cancel();
    return super.close();
  }
}
