import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhan/domain/adhan_use_cases.dart';
import 'package:qurb/features/adhan/presentation/cubit/adhan_state.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

class AdhanCubit extends Cubit<AdhanState> {
  AdhanCubit({
    required this._getSettings,
    required this._setOff,
    required this._setVirtueOff,
    required this._setExtraOff,
    required this._setVoice,
    required this._preview,
    required this._stopPreview,
    required WatchPreviewEndUseCase watchPreviewEnd,
  }) : super(const AdhanState()) {
    _previewEnd = watchPreviewEnd().listen(
      (_) => emit(state.copyWith(playing: null)),
    );
  }

  final GetAdhanSettingsUseCase _getSettings;
  final SetAdhanOffUseCase _setOff;
  final SetVirtueOffUseCase _setVirtueOff;
  final SetExtraNoticeOffUseCase _setExtraOff;
  final SetVoiceUseCase _setVoice;
  final PreviewVoiceUseCase _preview;
  final StopPreviewUseCase _stopPreview;
  late final StreamSubscription<void> _previewEnd;

  Future<void> load() async {
    final result = await _getSettings();
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => state.copyWith(failure: failure),
        (settings) => state.copyWith(settings: settings, failure: null),
      ),
    );
  }

  Future<void> toggle(Prayer prayer) async {
    final off = state.settings?.off;
    if (off == null) return;
    await _save(() => _setOff(_flip(off, prayer)));
  }

  Future<void> toggleVirtue(Prayer prayer) async {
    final off = state.settings?.virtueOff;
    if (off == null) return;
    await _save(() => _setVirtueOff(_flip(off, prayer)));
  }

  Future<void> toggleExtra(ExtraTime extra) async {
    final off = state.settings?.extraOff;
    if (off == null) return;
    await _save(() => _setExtraOff(_flip(off, extra)));
  }

  Set<T> _flip<T>(Set<T> values, T value) =>
      values.contains(value) ? values.difference({value}) : {...values, value};

  /// No [voiceId] means random.
  Future<void> choose(String? voiceId, {required bool isFajr}) =>
      _save(() => _setVoice(voiceId, isFajr: isFajr));

  /// Plays [voiceId], or stops it when it is the one that plays. False when it could not play.
  Future<bool> togglePreview(String voiceId) async {
    if (state.playing == voiceId) {
      await stopPreview();
      return true;
    }
    // Shown at once, so a second tap stops it. The phone stops the last voice by itself.
    emit(state.copyWith(playing: voiceId));
    final isPlaying = (await _preview(voiceId)).getOrElse(() => false);
    if (!isClosed && !isPlaying && state.playing == voiceId) {
      emit(state.copyWith(playing: null));
    }
    return isPlaying;
  }

  Future<void> stopPreview() async {
    if (state.playing == null) return;
    emit(state.copyWith(playing: null));
    await _stopPreview();
  }

  Future<void> _save(Future<Either<Failure, Unit>> Function() action) async {
    final result = await action();
    if (isClosed) return;
    await result.fold<Future<void>>(
      (failure) async => emit(state.copyWith(failure: failure)),
      (_) => load(),
    );
  }

  @override
  Future<void> close() async {
    await _previewEnd.cancel();
    if (state.playing != null) await _stopPreview();
    return super.close();
  }
}
