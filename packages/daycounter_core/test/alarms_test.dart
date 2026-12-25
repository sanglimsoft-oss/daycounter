import 'package:daycounter_core/daycounter_core.dart';
import 'package:test/test.dart';

CalendarDate d(String text) => CalendarDate.parse(text);

CounterItem item(
  CounterKind kind,
  String date,
  List<int> alarms, {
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
      alarmDays: alarms,
      countStartDay: countStartDay,
      repeatsYearly: yearly,
    );

void main() {
  test('since alarms fall on the shown number', () {
    final counter = item(
      CounterKind.since,
      '2026-01-01',
      [100, 200],
      countStartDay: true,
    );
    expect(nextAlarm(counter, d('2026-01-01')), Alarm(d('2026-04-10'), 100));
    expect(nextAlarm(counter, d('2026-04-10')), Alarm(d('2026-04-10'), 100));
    expect(nextAlarm(counter, d('2026-04-11')), Alarm(d('2026-07-19'), 200));
    expect(nextAlarm(counter, d('2026-07-20')), isNull);
  });

  test('until alarms fall before the target', () {
    final target = item(CounterKind.until, '2026-03-10', [0, 7]);
    expect(nextAlarm(target, d('2026-03-01')), Alarm(d('2026-03-03'), 7));
    expect(nextAlarm(target, d('2026-03-04')), Alarm(d('2026-03-10'), 0));
    expect(nextAlarm(target, d('2026-03-11')), isNull);
  });

  test('yearly alarms move on to the following year', () {
    final birthday = item(CounterKind.until, '2000-05-05', [7], yearly: true);
    expect(nextAlarm(birthday, d('2026-04-29')), Alarm(d('2027-04-28'), 7));
    final early = item(CounterKind.until, '2026-05-05', [400], yearly: true);
    // 400 days before 5 May 2028 is 1 April 2027.
    expect(nextAlarm(early, d('2026-05-01')), Alarm(d('2027-04-01'), 400));
  });

  test('no alarm days means no alarm', () {
    final bare = item(CounterKind.until, '2026-05-05', []);
    expect(nextAlarm(bare, d('2026-01-01')), isNull);
  });
}
