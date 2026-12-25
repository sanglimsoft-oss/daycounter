import 'dart:convert';

import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

CalendarDate d(String text) => CalendarDate.parse(text);

CounterItem item(CounterKind kind, {List<int> alarms = const []}) =>
    CounterItem(
      id: 'a',
      title: 'Trip',
      kind: kind,
      date: d('2026-01-01'),
      icon: 'star',
      color: 0xFF112233,
      alarmDays: alarms,
    );

void main() {
  test('sorts alarm days and drops duplicates', () {
    expect(item(CounterKind.since, alarms: [100, 1, 100]).alarmDays, [1, 100]);
  });

  test('reset records the finished run', () {
    final reset =
        item(CounterKind.since).reset(d('2026-01-11')).reset(d('2026-01-11'));
    expect(reset.date, d('2026-01-11'));
    expect(reset.history.map((r) => r.days), [10, 0]);
    expect(() => reset.reset(d('2026-01-10')), throwsArgumentError);
    expect(
      () => item(CounterKind.until).reset(d('2026-02-01')),
      throwsStateError,
    );
  });

  test('rejects invalid values', () {
    expect(
      () => item(CounterKind.since, alarms: [0]),
      throwsRangeError,
    );
    expect(item(CounterKind.until, alarms: [0]).alarmDays, [0]);
    expect(
      () => item(CounterKind.since).copyWith(repeatsYearly: true),
      throwsArgumentError,
    );
    expect(
      () => item(CounterKind.until).copyWith(countStartDay: true),
      throwsArgumentError,
    );
    expect(
      () => item(CounterKind.since).copyWith(title: '  '),
      throwsArgumentError,
    );
  });

  test('round trips through JSON', () {
    final original = item(
      CounterKind.since,
      alarms: [100],
    ).reset(d('2026-03-01'));
    final text = jsonEncode(original.toJson());
    final restored = CounterItem.fromJson(jsonDecode(text));
    expect(jsonEncode(restored.toJson()), text);
    final extra = {...original.toJson(), 'later': true};
    expect(CounterItem.fromJson(extra).history, original.history);
  });

  test('rejects broken JSON', () {
    final json = item(CounterKind.since).toJson();
    for (final broken in <Object?>[
      [],
      {...json, 'version': 2},
      {...json, 'kind': 'never'},
      {...json, 'date': '2026-02-30'},
      {...json, 'color': -1},
      {
        ...json,
        'alarmDays': ['1'],
      },
      {
        ...json,
        'history': [
          ['2026-02-01', '2026-01-01'],
        ],
      },
    ]) {
      expect(() => CounterItem.fromJson(broken), throwsFormatException);
    }
  });
}
