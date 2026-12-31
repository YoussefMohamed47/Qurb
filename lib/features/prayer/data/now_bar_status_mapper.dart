import 'package:qurb/features/prayer/domain/now_bar_status.dart';

T _byName<T extends Enum>(List<T> values, Object? name) =>
    values.byName((name! as String).toLowerCase());

DateTime _time(Object? millis) =>
    DateTime.fromMillisecondsSinceEpoch(millis! as int);

NowBarStatus statusFromMap(Map<Object?, Object?> map) {
  bool flag(String key) => map[key]! as bool;
  Map<Object?, Object?> child(String key) => map[key]! as Map<Object?, Object?>;
  Set<ExtraTime> extraTimes(String key) => {
    for (final extra in map[key]! as List<Object?>)
      _byName(ExtraTime.values, extra),
  };
  final state = map['state'] as Map<Object?, Object?>?;
  return NowBarStatus(
    areaName: map['areaName'] as String?,
    hasLocation: flag('hasLocation'),
    strip: [
      for (final item
          in (map['strip']! as List<Object?>).cast<Map<Object?, Object?>>())
        StripItem(
          prayer: _byName(Prayer.values, item['prayer']),
          isJumuah: item['isJumuah']! as bool,
          at: _time(item['at']),
          progress: item['progress']! as int,
        ),
    ],
    extraTimes: [
      for (final item
          in (map['extraTimes']! as List<Object?>)
              .cast<Map<Object?, Object?>>())
        ExtraItem(
          extra: _byName(ExtraTime.values, item['extra']),
          at: _time(item['at']),
          progress: item['progress']! as int,
        ),
    ],
    homeExtraTimes: extraTimes('homeExtraTimes'),
    nowBarExtraTimes: extraTimes('nowBarExtraTimes'),
    isHourlyDhikrOn: flag('isHourlyDhikrOn'),
    date: {
      for (final MapEntry(:key, :value) in child('date').entries)
        _byName(DatePart.values, key): value! as String,
    },
    hiddenDateParts: {
      for (final part in map['hiddenDateParts']! as List<Object?>)
        _byName(DatePart.values, part),
    },
    hijriAdjustment: map['hijriAdjustment']! as int,
    prayer: state == null
        ? null
        : CurrentPrayer(
            current: state['current'] == null
                ? null
                : _byName(Prayer.values, state['current']),
            next: _byName(Prayer.values, state['next']),
            isJumuah: state['isJumuah']! as bool,
            isNextJumuah: state['isNextJumuah']! as bool,
            nextAt: _time(state['nextAt']),
            changesAt: _time(state['changesAt']),
          ),
    method: map['method']! as String,
    methods: (map['methods']! as List<Object?>).cast<String>(),
    offsets: {
      for (final MapEntry(:key, :value) in child('offsets').entries)
        _byName(Prayer.values, key): value! as int,
    },
    canPostPromoted: flag('canPostPromoted'),
    isPosted: flag('isPosted'),
    hasPromotable: flag('hasPromotable'),
    isPromoted: flag('isPromoted'),
    exactAlarmsAllowed: flag('exactAlarmsAllowed'),
    access: {
      Access.notifications: flag('notificationsAllowed'),
      Access.location: flag('locationAllowed'),
      Access.preciseLocation: flag('preciseLocationAllowed'),
      Access.locationService: flag('locationServiceOn'),
      Access.backgroundLocation: flag('backgroundLocationAllowed'),
      Access.battery: flag('batteryExempt'),
    },
  );
}

LocationCheck locationCheckFromName(String name) =>
    _byName(LocationCheck.values, name);
