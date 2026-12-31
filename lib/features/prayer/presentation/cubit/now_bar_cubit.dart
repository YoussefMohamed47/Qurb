import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/domain/now_bar_use_cases.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_state.dart';

/// [failed] means the native side gave no usable answer, so nothing is known about the place.
enum LocateResult { asked, updated, unchanged, unnamed, notFound, failed }

class NowBarCubit extends Cubit<NowBarState> {
  NowBarCubit({
    required this._getStatus,
    required WatchNowBarChangesUseCase watchChanges,
    required this._showAgain,
    required this._setMethod,
    required this._setOffset,
    required this._setHijriAdjustment,
    required this._setHiddenDateParts,
    required this._setHomeExtraTimes,
    required this._setNowBarExtraTimes,
    required this._setHourlyDhikr,
    required this._requestAccess,
    required this._checkLocation,
    required this._openQuranSource,
    required this._openPromotionSettings,
  }) : super(const NowBarState()) {
    _changes = watchChanges().listen((_) => load());
  }

  final GetNowBarStatusUseCase _getStatus;
  final ShowAgainUseCase _showAgain;
  final SetMethodUseCase _setMethod;
  final SetOffsetUseCase _setOffset;
  final SetHijriAdjustmentUseCase _setHijriAdjustment;
  final SetHiddenDatePartsUseCase _setHiddenDateParts;
  final SetHomeExtraTimesUseCase _setHomeExtraTimes;
  final SetNowBarExtraTimesUseCase _setNowBarExtraTimes;
  final SetHourlyDhikrUseCase _setHourlyDhikr;
  final RequestAccessUseCase _requestAccess;
  final CheckLocationUseCase _checkLocation;
  final OpenQuranSourceUseCase _openQuranSource;
  final OpenPromotionSettingsUseCase _openPromotionSettings;
  late final StreamSubscription<void> _changes;

  Future<void> load() async {
    final result = await _getStatus();
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => state.copyWith(failure: failure),
        (status) => state.copyWith(status: status, failure: null),
      ),
    );
  }

  Future<void> showAgain() => _run(_showAgain.call);

  Future<void> selectMethod(String method) => _run(() => _setMethod(method));

  Future<void> changeOffset(Prayer prayer, int minutes) =>
      _run(() => _setOffset(prayer, minutes));

  Future<void> changeHijriAdjustment(int days) =>
      _run(() => _setHijriAdjustment(days));

  Future<void> toggleDatePart(DatePart part) async {
    final hidden = state.status?.hiddenDateParts;
    if (hidden == null) return;
    await _run(
      () => _setHiddenDateParts(
        hidden.contains(part) ? hidden.difference({part}) : {...hidden, part},
      ),
    );
  }

  Future<void> toggleHomeExtraTime(ExtraTime extra) async {
    final chosen = state.status?.homeExtraTimes;
    if (chosen == null) return;
    await _run(() => _setHomeExtraTimes(_toggled(chosen, extra)));
  }

  Future<void> toggleNowBarExtraTime(ExtraTime extra) async {
    final chosen = state.status?.nowBarExtraTimes;
    if (chosen == null) return;
    await _run(() => _setNowBarExtraTimes(_toggled(chosen, extra)));
  }

  Future<void> switchHourlyDhikr({required bool isOn}) =>
      _run(() => _setHourlyDhikr(isOn: isOn));

  Set<ExtraTime> _toggled(Set<ExtraTime> chosen, ExtraTime extra) =>
      chosen.contains(extra) ? chosen.difference({extra}) : {...chosen, extra};

  Future<void> requestAccess(Access access) =>
      _run(() => _requestAccess(access));

  /// Asks for whatever blocks the location first. The native side then looks for the place by
  /// itself when the app resumes.
  Future<LocateResult> locate() async {
    final blocker = state.status?.locationBlocker;
    if (blocker != null) {
      await requestAccess(blocker);
      return LocateResult.asked;
    }
    emit(state.copyWith(isLocating: true));
    final result = (await _checkLocation()).fold(
      (_) => LocateResult.failed,
      (check) => switch (check) {
        LocationCheck.updated => LocateResult.updated,
        LocationCheck.unchanged => LocateResult.unchanged,
        LocationCheck.unnamed => LocateResult.unnamed,
        LocationCheck.missing => LocateResult.notFound,
      },
    );
    if (isClosed) return result;
    emit(state.copyWith(isLocating: false));
    await load();
    return result;
  }

  /// False when the site did not open.
  Future<bool> openQuranSource() async =>
      (await _openQuranSource()).getOrElse(() => false);

  /// False when this phone has no such settings screen.
  Future<bool> openPromotionSettings() async =>
      (await _openPromotionSettings()).getOrElse(() => false);

  Future<void> _run(Future<Either<Failure, Unit>> Function() action) async {
    final result = await action();
    if (isClosed) return;
    await result.fold<Future<void>>(
      (failure) async => emit(state.copyWith(failure: failure)),
      (_) => load(),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
