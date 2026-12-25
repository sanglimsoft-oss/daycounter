import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

CalendarDate d(String text) => CalendarDate.parse(text);

CounterItem item(
  CounterKind kind,
  String date, {
  bool countStartDay = false,
  bool yearly = false,
}) =>
    CounterItem(
      id: 'a',
      title: 't',
      kind: kind,
      date: d(date),
      icon: 'star',
      color: 0,
      countStartDay: countStartDay,
      repeatsYearly: yearly,
    );

void main() {
  test('counts since a date, with or without the start day', () {
    final plain = item(CounterKind.since, '2026-01-01');
    final inclusive = item(
      CounterKind.since,
      '2026-01-01',
      countStartDay: true,
    );
    expect(countDays(plain, d('2026-01-01')), 0);
    expect(countDays(inclusive, d('2026-01-01')), 1);
    expect(countDays(inclusive, d('2026-04-10')), 100);
    expect(countDays(inclusive, d('2025-12-31')), -1);
    expect(dDayLabel(plain, d('2026-01-04')), 'D+3');
  });

  test('counts down and past a target', () {
    final target = item(CounterKind.until, '2026-03-01');
    expect(dDayLabel(target, d('2026-02-26')), 'D-3');
    expect(dDayLabel(target, d('2026-03-01')), 'D-Day');
    expect(dDayLabel(target, d('2026-03-03')), 'D+2');
    expect(countDays(target, d('2026-03-03')), -2);
  });

  test('finds the next yearly return', () {
    final anchor = d('2024-02-29');
    expect(nextYearly(anchor, d('2023-01-01')), anchor);
    expect(nextYearly(anchor, d('2025-01-01')), d('2025-02-28'));
    expect(nextYearly(anchor, d('2025-03-01')), d('2026-02-28'));
    expect(nextYearly(anchor, d('2028-02-29')), d('2028-02-29'));
    final birthday = item(CounterKind.until, '2000-05-05', yearly: true);
    expect(countDays(birthday, d('2026-05-05')), 0);
    expect(countDays(birthday, d('2026-05-06')), 364);
  });
}
