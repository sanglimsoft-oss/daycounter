import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

CalendarDate d(String text) => CalendarDate.parse(text);

Period between(String from, String to) => Period.between(d(from), d(to));

void main() {
  test('splits into years, months and days', () {
    expect(between('2024-03-15', '2026-05-20'), const Period(2, 2, 5));
    expect(between('2026-05-20', '2024-03-15'), const Period(2, 2, 5));
    expect(between('2026-01-01', '2026-01-01'), const Period(0, 0, 0));
    expect(between('2025-12-20', '2026-01-19'), const Period(0, 0, 30));
  });

  test('completes a month on a shorter month end', () {
    expect(between('2025-01-31', '2025-02-28'), const Period(0, 1, 0));
    expect(between('2024-01-31', '2024-02-28'), const Period(0, 0, 28));
    expect(between('2025-01-31', '2025-03-01'), const Period(0, 1, 1));
    expect(between('2024-02-29', '2025-02-28'), const Period(1, 0, 0));
  });
}
