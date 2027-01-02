import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

part 'adhan_settings.freezed.dart';

/// A recording of the adhan. The Fajr adhan has words of its own, so [isFajr] ones are never mixed
/// with the others.
@freezed
abstract class Voice with _$Voice {
  const factory Voice({
    required String id,
    required String name,
    required bool isFajr,
  }) = _Voice;
}

/// A chosen voice that is null means random.
@freezed
abstract class AdhanSettings with _$AdhanSettings {
  const factory AdhanSettings({
    /// The prayers whose adhan is switched off.
    required Set<Prayer> off,

    /// The prayers whose hadith is switched off. It does not depend on [off].
    required Set<Prayer> virtueOff,

    /// Which of sunrise and Duha has its notification switched off.
    required Set<ExtraTime> extraOff,
    required String? voice,
    required String? fajrVoice,
    required List<Voice> voices,
  }) = _AdhanSettings;

  const AdhanSettings._();

  List<Voice> voicesFor({required bool isFajr}) =>
      voices.where((voice) => voice.isFajr == isFajr).toList();

  String? chosen({required bool isFajr}) => isFajr ? fajrVoice : voice;
}
