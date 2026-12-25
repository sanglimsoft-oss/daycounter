import 'calendar_date.dart';
import 'json.dart';

/// Whether an item counts from a past date or toward a coming one.
enum CounterKind {
  /// Days elapsed since the date.
  since,

  /// Days left until the date.
  until,
}

/// A finished run of a `since` item, recorded when it was reset.
final class ResetRecord {
  /// Creates a record; [end] must not be before [start].
  ResetRecord(this.start, this.end) {
    if (end.isBefore(start)) throw ArgumentError.value(end, 'end');
  }

  /// The date the run began.
  final CalendarDate start;

  /// The date it was reset.
  final CalendarDate end;

  /// Length of the run in days.
  int get days => start.daysUntil(end);

  @override
  bool operator ==(Object other) =>
      other is ResetRecord && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// One thing being counted. Immutable.
final class CounterItem {
  /// Creates an item.
  ///
  /// [alarmDays] are shown numbers for `since` items (100 = the 100th day,
  /// at least 1) and days left for `until` items (0 = the day itself).
  /// [countStartDay] applies to `since` items and [repeatsYearly] to `until`
  /// items. [color] is a 32-bit ARGB value.
  CounterItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.date,
    required this.icon,
    required this.color,
    Iterable<int> alarmDays = const [],
    this.countStartDay = false,
    this.repeatsYearly = false,
    Iterable<ResetRecord> history = const [],
  })  : alarmDays = List.unmodifiable(alarmDays.toSet().toList()..sort()),
        history = List.unmodifiable(history) {
    if (id.isEmpty) throw ArgumentError.value(id, 'id');
    if (title.trim().isEmpty) throw ArgumentError.value(title, 'title');
    if (icon.isEmpty) throw ArgumentError.value(icon, 'icon');
    RangeError.checkValueInInterval(color, 0, 0xFFFFFFFF, 'color');
    final lowest = kind == CounterKind.since ? 1 : 0;
    for (final days in this.alarmDays) {
      RangeError.checkValueInInterval(days, lowest, maxAlarmDays, 'alarmDays');
    }
    if (countStartDay && kind != CounterKind.since) {
      throw ArgumentError('countStartDay is only for since items');
    }
    if (repeatsYearly && kind != CounterKind.until) {
      throw ArgumentError('repeatsYearly is only for until items');
    }
    if (this.history.isNotEmpty && kind != CounterKind.since) {
      throw ArgumentError('Only since items have a history');
    }
  }

  /// Reads an item written by [toJson].
  factory CounterItem.fromJson(Object? json) {
    final map = readObject(json);
    final kind = CounterKind.values.asNameMap()[map['kind']];
    if (kind == null) throw FormatException('Unknown kind: ${map['kind']}');
    CalendarDate date(Object? value) => value is String
        ? CalendarDate.parse(value)
        : throw FormatException('Invalid date: $value');
    final alarms = [
      for (final value in read<List<Object?>>(map, 'alarmDays'))
        value is int ? value : throw const FormatException('Invalid alarm day'),
    ];
    return decode(
      () => CounterItem(
        id: read<String>(map, 'id'),
        title: read<String>(map, 'title'),
        kind: kind,
        date: date(map['date']),
        icon: read<String>(map, 'icon'),
        color: read<int>(map, 'color'),
        alarmDays: alarms,
        countStartDay: read<bool>(map, 'countStartDay'),
        repeatsYearly: read<bool>(map, 'repeatsYearly'),
        history: [
          for (final record in read<List<Object?>>(map, 'history'))
            if (record case [final start, final end])
              ResetRecord(date(start), date(end))
            else
              throw const FormatException('Invalid history record'),
        ],
      ),
    );
  }

  /// The largest accepted alarm day (about 100 years).
  static const maxAlarmDays = 36525;

  /// Stable identifier chosen by the caller.
  final String id;

  /// Display title.
  final String title;

  /// Counting direction.
  final CounterKind kind;

  /// The start date (`since`) or target date (`until`).
  final CalendarDate date;

  /// Name of the icon, interpreted by the app.
  final String icon;

  /// ARGB color.
  final int color;

  /// Alarm days, sorted and without duplicates.
  final List<int> alarmDays;

  /// Whether the start date counts as day 1.
  final bool countStartDay;

  /// Whether the target comes back every year.
  final bool repeatsYearly;

  /// Earlier runs, oldest first.
  final List<ResetRecord> history;

  /// Starts a `since` item over at [on], keeping the old run in [history].
  ///
  /// Throws a [StateError] for `until` items and an [ArgumentError] if [on]
  /// is before [date].
  CounterItem reset(CalendarDate on) {
    if (kind != CounterKind.since) {
      throw StateError('Only since items can be reset');
    }
    return copyWith(date: on, history: [...history, ResetRecord(date, on)]);
  }

  /// A copy with the given fields replaced.
  CounterItem copyWith({
    String? title,
    CalendarDate? date,
    String? icon,
    int? color,
    Iterable<int>? alarmDays,
    bool? countStartDay,
    bool? repeatsYearly,
    Iterable<ResetRecord>? history,
  }) =>
      CounterItem(
        id: id,
        title: title ?? this.title,
        kind: kind,
        date: date ?? this.date,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        alarmDays: alarmDays ?? this.alarmDays,
        countStartDay: countStartDay ?? this.countStartDay,
        repeatsYearly: repeatsYearly ?? this.repeatsYearly,
        history: history ?? this.history,
      );

  /// The JSON form of this item.
  Map<String, Object?> toJson() => {
        'version': 1,
        'id': id,
        'title': title,
        'kind': kind.name,
        'date': date.toString(),
        'icon': icon,
        'color': color,
        'alarmDays': alarmDays,
        'countStartDay': countStartDay,
        'repeatsYearly': repeatsYearly,
        'history': [
          for (final record in history)
            [record.start.toString(), record.end.toString()],
        ],
      };
}
