import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/adhan/data/adhan_data_source.dart';
import 'package:qurb/features/adhan/domain/adhan_repository.dart';
import 'package:qurb/features/adhan/domain/adhan_settings.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

class AdhanRepositoryImpl implements AdhanRepository {
  const AdhanRepositoryImpl(this._source);

  final AdhanDataSource _source;

  @override
  Stream<void> get previewEnded => _source.previewEnded;

  @override
  Future<Either<Failure, AdhanSettings>> getSettings() => guardNative(
    () async => adhanSettingsFromMap(await _source.getSettings()),
  );

  @override
  Future<Either<Failure, Unit>> setOff(Set<Prayer> prayers) =>
      _send('setOff', prayers.map(nativeName).toList());

  @override
  Future<Either<Failure, Unit>> setVirtueOff(Set<Prayer> prayers) =>
      _send('setVirtueOff', prayers.map(nativeName).toList());

  @override
  Future<Either<Failure, Unit>> setExtraOff(Set<ExtraTime> extras) =>
      _send('setExtraOff', extras.map(nativeName).toList());

  @override
  Future<Either<Failure, Unit>> setVoice(
    String? voiceId, {
    required bool isFajr,
  }) => _send('setVoice', {'isFajr': isFajr, 'voice': voiceId});

  @override
  Future<Either<Failure, bool>> preview(String voiceId) => guardNative(
    () async => await _source.call<bool>('preview', voiceId) ?? false,
  );

  @override
  Future<Either<Failure, Unit>> stopPreview() => _send('stopPreview');

  Future<Either<Failure, Unit>> _send(String method, [Object? arguments]) =>
      guardNative(() async {
        await _source.call<void>(method, arguments);
        return unit;
      });
}

Set<Prayer> _prayers(Object? names) => {
  for (final name in names! as List<Object?>)
    Prayer.values.byName((name! as String).toLowerCase()),
};

AdhanSettings adhanSettingsFromMap(Map<Object?, Object?> map) => AdhanSettings(
  off: _prayers(map['off']),
  virtueOff: _prayers(map['virtueOff']),
  extraOff: {
    for (final name in map['extraOff']! as List<Object?>)
      ExtraTime.values.byName((name! as String).toLowerCase()),
  },
  voice: map['voice'] as String?,
  fajrVoice: map['fajrVoice'] as String?,
  voices: [
    for (final voice
        in (map['voices']! as List<Object?>).cast<Map<Object?, Object?>>())
      Voice(
        id: voice['id']! as String,
        name: voice['name']! as String,
        isFajr: voice['isFajr']! as bool,
      ),
  ],
);
