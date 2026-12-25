import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

void main() {
  CounterItem item({bool countStartDay = false}) => CounterItem(
        id: 'a',
        title: 'a',
        kind: CounterKind.since,
        date: CalendarDate(2026, 1, 1),
        icon: 'star',
        color: 0xFF000000,
        countStartDay: countStartDay,
      );

  test('mixes 100-day marks and anniversaries by date', () {
    expect(upcomingMilestones(item(), CalendarDate(2026, 10, 1), count: 3), [
      Milestone(CalendarDate(2026, 10, 28), days: 300),
      Milestone(CalendarDate(2027, 1, 1), years: 1),
      Milestone(CalendarDate(2027, 2, 5), days: 400),
    ]);
  });

  test('keeps a milestone that falls today', () {
    final first = upcomingMilestones(
      item(countStartDay: true),
      CalendarDate(2026, 4, 10),
      count: 1,
    );
    expect(first, [Milestone(CalendarDate(2026, 4, 10), days: 100)]);
  });

  test('is empty for until items', () {
    final until = CounterItem(
      id: 'b',
      title: 'b',
      kind: CounterKind.until,
      date: CalendarDate(2027, 1, 1),
      icon: 'star',
      color: 0xFF000000,
    );
    expect(upcomingMilestones(until, CalendarDate(2026, 1, 1)), isEmpty);
  });
}
