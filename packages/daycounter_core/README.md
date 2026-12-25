# daycounter_core

Core logic of the SanglimSoft Day Count Widget app, in pure Dart with no dependencies.

- "Days since" and "days until" items, with a reset history
- Calendar-day counting that ignores the time of day and daylight saving
- Spans as years, months and days
- Average, longest and shortest run between resets
- The next alarm date, and targets that repeat every year
- A day-by-day timeline for home screen widgets

```dart
import 'package:daycounter_core/daycounter_core.dart';

void main() {
  final item = CounterItem(
    id: '1',
    title: 'Exam',
    kind: CounterKind.until,
    date: CalendarDate(2027, 3, 1),
    icon: 'school',
    color: 0xFF3366CC,
    alarmDays: [30, 7, 0],
  );
  final today = CalendarDate.of(DateTime.now());
  print(dDayLabel(item, today));
  print(nextAlarm(item, today));
}
```

## Limits

- Gregorian calendar only, years 1 to 9999; no lunar dates.
- A 29 February anniversary falls on 28 February in common years.
- Alarm dates have no time of day; scheduling notifications is up to your app.
- The caller decides what "today" is, usually from the device's local time.

## License

Apache-2.0. The SanglimSoft name, app names and icons are not included; see `NOTICE`.
