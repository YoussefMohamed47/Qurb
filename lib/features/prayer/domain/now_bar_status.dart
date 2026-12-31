import 'package:freezed_annotation/freezed_annotation.dart';

part 'now_bar_status.freezed.dart';

enum Prayer { fajr, dhuhr, asr, maghrib, isha }

/// A time shown beside the five prayers. It has no adhan.
enum ExtraTime { sunrise, duha }

/// A part of the date that can be hidden.
enum DatePart { day, gregorian, hijri }

/// Something the user has to allow for the Now Bar to stay visible.
enum Access {
  notifications,
  location,
  preciseLocation,
  locationService,
  backgroundLocation,
  battery,
}

/// How a search for the place ended. [unnamed]: the place is saved, but its name is not known.
enum LocationCheck { updated, unchanged, unnamed, missing }

/// Why the notification is not showing.
enum NotPostedReason { notificationsOff, noLocation, dismissed }

@freezed
abstract class CurrentPrayer with _$CurrentPrayer {
  const factory CurrentPrayer({
    /// Set only during the ten minutes after an adhan.
    required Prayer? current,
    required Prayer next,

    /// Dhuhr of a Friday, for the prayer on screen and for the next one.
    required bool isJumuah,
    required bool isNextJumuah,
    required DateTime nextAt,
    required DateTime changesAt,
  }) = _CurrentPrayer;
}

/// One of the five prayers. Its bar goes from 0 at the prayer before it to 100 at its adhan.
@freezed
abstract class StripItem with _$StripItem {
  const factory StripItem({
    required Prayer prayer,
    required bool isJumuah,
    required DateTime at,
    required int progress,
  }) = _StripItem;
}

/// Sunrise or Duha. Its bar goes from 0 at Fajr, or at the chosen time before it, to 100 at its own.
@freezed
abstract class ExtraItem with _$ExtraItem {
  const factory ExtraItem({
    required ExtraTime extra,
    required DateTime at,
    required int progress,
  }) = _ExtraItem;
}

/// A snapshot of what the native side holds and shows.
@freezed
abstract class NowBarStatus with _$NowBarStatus {
  const factory NowBarStatus({
    required String? areaName,
    required bool hasLocation,

    /// Fajr to Isha of the day being shown. Empty while the place is unknown.
    required List<StripItem> strip,

    /// Those of [homeExtraTimes], on the day being shown. Empty while the place is unknown.
    required List<ExtraItem> extraTimes,

    /// Chosen for the home screen. Each widget has its own choice.
    required Set<ExtraTime> homeExtraTimes,

    /// Chosen for the Now Bar, which then counts to them.
    required Set<ExtraTime> nowBarExtraTimes,

    /// The notification of one dhikr every hour.
    required bool isHourlyDhikrOn,
    required Map<DatePart, String> date,

    /// Left out of the home screen. Each widget has its own choice.
    required Set<DatePart> hiddenDateParts,

    /// Days added to the calculated Hijri date.
    required int hijriAdjustment,
    required CurrentPrayer? prayer,
    required String method,
    required List<String> methods,
    required Map<Prayer, int> offsets,
    required bool canPostPromoted,
    required bool isPosted,
    required bool hasPromotable,
    required bool isPromoted,
    required bool exactAlarmsAllowed,
    required Map<Access, bool> access,
  }) = _NowBarStatus;

  const NowBarStatus._();

  List<String> get shownDate => [
    for (final MapEntry(key: part, value: text) in date.entries)
      if (!hiddenDateParts.contains(part)) text,
  ];

  NotPostedReason? get notPostedReason {
    if (isPosted) return null;
    if (access[Access.notifications] != true) {
      return NotPostedReason.notificationsOff;
    }
    if (!hasLocation) return NotPostedReason.noLocation;
    return NotPostedReason.dismissed;
  }

  /// What stops the phone from finding the place, or null if nothing does.
  Access? get locationBlocker {
    if (access[Access.location] != true) return Access.location;
    if (access[Access.locationService] != true) return Access.locationService;
    return null;
  }

  /// In the order they should be asked for. Android refuses background location before location,
  /// and asks for the precise one together with it.
  List<Access> get missingAccess => [
    for (final item in Access.values)
      if (access[item] != true &&
          !((item == Access.backgroundLocation ||
                  item == Access.preciseLocation) &&
              access[Access.location] != true))
        item,
  ];
}
