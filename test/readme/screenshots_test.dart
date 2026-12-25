// Walks through the main screens with made-up data. To save them for the README:
// SHOTS=1 flutter test test/readme
import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show item, now, pumpApp, reminders, tapText;
import 'shot.dart';

List<ResetRecord> _runs(List<(int, int)> starts) => [
  for (var i = 0; i + 1 < starts.length; i++)
    ResetRecord(
      CalendarDate(2026, starts[i].$1, starts[i].$2),
      CalendarDate(2026, starts[i + 1].$1, starts[i + 1].$2),
    ),
];

void main() {
  setUpAll(loadShotFonts);

  testWidgets('screenshots', (tester) async {
    now = DateTime(2026, 12, 20, 9);
    reminders.allowed = true;
    final items = [
      item(
        'water',
        title: 'Water the monstera',
        date: CalendarDate(2026, 12, 14),
        alarmDays: [7],
        history: _runs([
          (10, 30),
          (11, 7),
          (11, 14),
          (11, 23),
          (11, 30),
          (12, 7),
          (12, 14),
        ]),
      ).copyWith(icon: 'plant', color: 0xFF5E8A55),
      item(
        'trip',
        title: 'Trip to the coast',
        kind: CounterKind.until,
        date: CalendarDate(2027, 2, 6),
      ).copyWith(icon: 'travel', color: 0xFF4A78A8),
      item(
        'filter',
        title: 'Changed the air filter',
        date: CalendarDate(2026, 9, 28),
      ).copyWith(icon: 'tools', color: 0xFFA07C30),
      item(
        'birthday',
        title: "Mia's birthday",
        kind: CounterKind.until,
        date: CalendarDate(2027, 1, 9),
        repeatsYearly: true,
      ).copyWith(icon: 'cake', color: 0xFFA85C74),
      item(
        'hair',
        title: 'Haircut',
        date: CalendarDate(2026, 11, 18),
      ).copyWith(icon: 'haircut', color: 0xFF7C6BA8),
    ];
    await pumpApp(tester, items: items);
    // pumpApp sets up a small test window; use the README size instead.
    usePhone(tester);
    await tester.pumpAndSettle();
    await saveShot(tester, 'home');

    await tapText(tester, 'Water the monstera');
    await saveShot(tester, 'item');

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await saveShot(tester, 'edit');
  });
}
