import 'package:qurb/features/prayer/domain/now_bar_status.dart';

/// The native side uses upper-case enum names.
String nativeName(Enum value) => value.name.toUpperCase();

T _byName<T extends Enum>(List<T> values, Object? name) =>
    values.byName((name! as String).toLowerCase());

DateTime _time(Object? millis) =>
    DateTime.fromMillisecondsSinceEpoch(millis! as int);

NowBarStatus statusFromMap(Map<Object?, Object?> map) {
  bool flag(String key) => map[key]! as bool;
  Map<Object?, Object?> child(String key) => map[key]! as Map<Object?, Object?>;
  final state = map['state'] as Map<Object?, Object?>?;
  return NowBarStatus(
    areaName: map['areaName'] as String?,
    hasLocation: flag('hasLocation'),
    times: {
      for (final MapEntry(:key, :value) in child('times').entries)
        _byName(Prayer.values, key): _time(value),
    },
    prayer: state == null
        ? null
        : CurrentPrayer(
            current: state['current'] == null
                ? null
                : _byName(Prayer.values, state['current']),
            next: _byName(Prayer.values, state['next']),
            nextAt: _time(state['nextAt']),
            changesAt: _time(state['changesAt']),
          ),
    method: map['method']! as String,
    methods: (map['methods']! as List<Object?>).cast<String>(),
    offsets: {
      for (final MapEntry(:key, :value) in child('offsets').entries)
        _byName(Prayer.values, key): value! as int,
    },
    variant: _byName(NowBarVariant.values, map['variant']),
    canPostPromoted: flag('canPostPromoted'),
    isPosted: flag('isPosted'),
    hasPromotable: flag('hasPromotable'),
    isPromoted: flag('isPromoted'),
    exactAlarmsAllowed: flag('exactAlarmsAllowed'),
    access: {
      Access.notifications: flag('notificationsAllowed'),
      Access.location: flag('locationAllowed'),
      Access.locationService: flag('locationServiceOn'),
      Access.backgroundLocation: flag('backgroundLocationAllowed'),
      Access.battery: flag('batteryExempt'),
    },
  );
}
