import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

void main() {
  final item = CounterItem(
    id: 'a',
    title: 't',
    kind: CounterKind.until,
    date: CalendarDate(2026, 3, 1),
    icon: 'star',
    color: 0,
  );

  test('lists one entry per day', () {
    final entries = widgetTimeline(item, CalendarDate(2026, 2, 28), length: 3);
    expect(entries, [
      TimelineEntry(CalendarDate(2026, 2, 28), 1, 'D-1'),
      TimelineEntry(CalendarDate(2026, 3, 1), 0, 'D-Day'),
      TimelineEntry(CalendarDate(2026, 3, 2), -1, 'D+1'),
    ]);
    expect(entries.first.toJson(), {
      'date': '2026-02-28',
      'number': 1,
      'label': 'D-1',
    });
  });

  test('limits the length', () {
    final today = CalendarDate(2026, 1, 1);
    expect(widgetTimeline(item, today).length, 30);
    expect(() => widgetTimeline(item, today, length: 0), throwsRangeError);
    expect(() => widgetTimeline(item, today, length: 367), throwsRangeError);
  });
}
