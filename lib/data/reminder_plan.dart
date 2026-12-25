import 'package:daycounter_core/daycounter_core.dart';

/// One notification to hand to the system.
class PlannedReminder {
  const PlannedReminder(this.when, this.title, this.body);

  /// Local time.
  final DateTime when;
  final String title;
  final String body;
}

/// The system keeps at most 64 pending notifications per app on iOS.
const maxPlannedReminders = 60;

/// The coming reminders of [items], soonest first.
List<PlannedReminder> planReminders(
  List<CounterItem> items, {
  required DateTime now,
  required int minuteOfDay,
  required bool korean,
}) {
  DateTime at(CalendarDate date) => DateTime(
    date.year,
    date.month,
    date.day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  );
  final today = CalendarDate.of(now);
  final first = at(today).isAfter(now) ? today : today.addDays(1);
  final plan = <PlannedReminder>[];
  for (final item in items) {
    for (final days in item.alarmDays) {
      final one = item.copyWith(alarmDays: [days]);
      var alarm = nextAlarm(one, first);
      // A yearly item gets this year and the next.
      for (var i = 0; alarm != null && i < 2; i++) {
        plan.add(
          PlannedReminder(
            at(alarm.date),
            item.title,
            reminderText(item, days, korean: korean),
          ),
        );
        alarm = item.repeatsYearly
            ? nextAlarm(one, alarm.date.addDays(1))
            : null;
      }
    }
  }
  plan.sort((a, b) => a.when.compareTo(b.when));
  return plan.take(maxPlannedReminders).toList();
}

String reminderText(CounterItem item, int days, {required bool korean}) {
  if (item.kind == CounterKind.since) {
    if (item.countStartDay) {
      return korean ? '오늘로 $days일째입니다.' : 'Today is day $days.';
    }
    return korean
        ? '$days일이 지났습니다.'
        : '$days ${days == 1 ? 'day has' : 'days have'} passed.';
  }
  if (days == 0) return korean ? '오늘입니다.' : 'Today is the day.';
  return korean ? '$days일 남았습니다.' : '$days ${days == 1 ? 'day' : 'days'} left.';
}
