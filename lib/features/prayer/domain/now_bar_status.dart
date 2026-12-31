import 'package:freezed_annotation/freezed_annotation.dart';

part 'now_bar_status.freezed.dart';

enum Prayer { fajr, dhuhr, asr, maghrib, isha }

/// The notification types compared in Phase 1.
enum NowBarVariant { official, automation, custom }

/// Something the user has to allow for the Now Bar to stay visible.
enum Access {
  notifications,
  location,
  locationService,
  backgroundLocation,
  battery,
}

/// Why the notification is not showing.
enum NotPostedReason { notificationsOff, noLocation, dismissed }

@freezed
abstract class CurrentPrayer with _$CurrentPrayer {
  const factory CurrentPrayer({
    /// Set only during the ten minutes after an adhan.
    required Prayer? current,
    required Prayer next,
    required DateTime nextAt,
    required DateTime changesAt,
  }) = _CurrentPrayer;
}

/// A snapshot of what the native side holds and shows.
@freezed
abstract class NowBarStatus with _$NowBarStatus {
  const factory NowBarStatus({
    required String? areaName,
    required bool hasLocation,
    required Map<Prayer, DateTime> times,
    required CurrentPrayer? prayer,
    required String method,
    required List<String> methods,
    required Map<Prayer, int> offsets,
    required NowBarVariant variant,
    required bool canPostPromoted,
    required bool isPosted,
    required bool hasPromotable,
    required bool isPromoted,
    required bool exactAlarmsAllowed,
    required Map<Access, bool> access,
  }) = _NowBarStatus;

  const NowBarStatus._();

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

  /// In the order they should be asked for. Android refuses background location before location.
  List<Access> get missingAccess => [
    for (final item in Access.values)
      if (access[item] != true &&
          !(item == Access.backgroundLocation &&
              access[Access.location] != true))
        item,
  ];
}
