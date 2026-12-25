import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

CalendarDate d(String text) => CalendarDate.parse(text);

void main() {
  test('counts days across leap years', () {
    expect(d('2024-02-28').daysUntil(d('2024-03-01')), 2);
    expect(d('2025-02-28').daysUntil(d('2025-03-01')), 1);
    expect(d('2024-01-01').daysUntil(d('2025-01-01')), 366);
    expect(d('2025-01-01').daysUntil(d('2024-01-01')), -366);
    expect(d('2100-02-28').addDays(1), d('2100-03-01'));
  });

  test('takes the date of the clock, whatever the time', () {
    final late = CalendarDate.of(DateTime(2026, 3, 8, 23, 59));
    final early = CalendarDate.of(DateTime(2026, 3, 9, 0, 1));
    expect(late.daysUntil(early), 1);
  });

  test('clamps month arithmetic to the month end', () {
    expect(d('2025-01-31').addMonths(1), d('2025-02-28'));
    expect(d('2024-01-31').addMonths(1), d('2024-02-29'));
    expect(d('2025-03-31').addMonths(-1), d('2025-02-28'));
    expect(d('2024-02-29').addYears(1), d('2025-02-28'));
    expect(d('2024-02-29').addYears(4), d('2028-02-29'));
  });

  test('rejects dates that do not exist', () {
    expect(() => CalendarDate(2025, 2, 29), throwsArgumentError);
    for (final text in ['2025-02-29', '2025-13-01', '2025-1-1', 'today']) {
      expect(() => d(text), throwsFormatException);
    }
  });
}
