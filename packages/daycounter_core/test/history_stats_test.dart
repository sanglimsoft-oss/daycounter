import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

ResetRecord run(int from, int to) =>
    ResetRecord(CalendarDate(2026, 1, from), CalendarDate(2026, 1, to));

void main() {
  test('summarises run lengths', () {
    final stats = HistoryStats.of([run(1, 11), run(11, 13), run(13, 16)])!;
    expect(stats.count, 3);
    expect(stats.average, 5);
    expect(stats.longest, 10);
    expect(stats.shortest, 2);
  });

  test('has nothing to say about an empty history', () {
    expect(HistoryStats.of([]), isNull);
  });

  test('rejects a run that ends before it starts', () {
    expect(() => run(2, 1), throwsArgumentError);
  });
}
