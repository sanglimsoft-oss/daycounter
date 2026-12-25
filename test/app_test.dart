import 'dart:convert';

import 'package:daycounter/app.dart';
import 'package:daycounter/data/app_data.dart';
import 'package:daycounter/data/reminder_plan.dart';
import 'package:daycounter/data/services.dart';
import 'package:daycounter/data/widget_payload.dart';
import 'package:daycounter/state.dart';
import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeReminders implements Reminders {
  bool allowed = false;
  bool grant = true;
  int requests = 0;
  List<PlannedReminder> plan = const [];

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed = grant;
  }

  @override
  Future<void> replace(List<PlannedReminder> plan) async => this.plan = plan;
}

class FakeWidget implements HomeScreenWidget {
  String? payload;

  @override
  Future<void> push(String payload) async => this.payload = payload;

  @override
  Future<bool> canPin() async => true;

  @override
  Future<void> pin() async {}
}

CounterItem item(
  String id, {
  String title = 'Filter',
  CounterKind kind = CounterKind.since,
  CalendarDate? date,
  List<int> alarmDays = const [],
  bool repeatsYearly = false,
  List<ResetRecord> history = const [],
}) => CounterItem(
  id: id,
  title: title,
  kind: kind,
  date: date ?? CalendarDate(2026, 12, 15),
  icon: 'star',
  color: 0xFF4A78A8,
  alarmDays: alarmDays,
  repeatsYearly: repeatsYearly,
  history: history,
);

final reminders = FakeReminders();
final homeWidget = FakeWidget();
var now = DateTime(2026, 12, 25, 8);

Future<AppStore> pumpApp(
  WidgetTester tester, {
  List<CounterItem> items = const [],
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  SharedPreferences.setMockInitialValues({});
  final store = AppStore(await SharedPreferences.getInstance());
  await store.save(AppData(items: items));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(store),
        remindersProvider.overrideWithValue(reminders),
        homeWidgetProvider.overrideWithValue(homeWidget),
        clockProvider.overrideWithValue(() => now),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Scrolls the page to the end so that every row is laid out.
Future<void> scrollThrough(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() {
    now = DateTime(2026, 12, 25, 8);
    reminders
      ..allowed = false
      ..grant = true
      ..requests = 0
      ..plan = const [];
    homeWidget.payload = null;
  });

  testWidgets('adds an item with a reminder and asks for permission once', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    expect(find.text('Nothing counted yet'), findsOneWidget);
    await tapText(tester, 'Add');
    await tester.enterText(find.byType(TextField), 'Water filter');
    await tester.pumpAndSettle();
    await tapText(tester, 'Day 30');
    await tapText(tester, 'Save');

    expect(find.text('Water filter'), findsOneWidget);
    expect(reminders.requests, 1);
    expect(store.load().items.single.alarmDays, [30]);
    expect(reminders.plan.single.when, DateTime(2027, 1, 24, 9));
    final payload = jsonDecode(homeWidget.payload!) as Map<String, Object?>;
    final first = (payload['items']! as List).single as Map;
    expect(first['title'], 'Water filter');
    expect((first['numbers'] as List).take(3), [0, 1, 2]);
  });

  testWidgets('keeps the item when permission is refused', (tester) async {
    reminders.grant = false;
    final store = await pumpApp(tester);
    await tapText(tester, 'Add');
    await tester.enterText(find.byType(TextField), 'Plants');
    await tester.pumpAndSettle();
    await tapText(tester, 'Day 7');
    await tapText(tester, 'Save');
    expect(store.load().items, hasLength(1));
    expect(find.textContaining('Allow notifications'), findsOneWidget);
  });

  testWidgets('resets, keeps history and undoes', (tester) async {
    final store = await pumpApp(tester, items: [item('a')]);
    expect(find.text('10'), findsOneWidget);
    await tapText(tester, 'Filter');
    await tapText(tester, 'Done today');
    expect(store.load().items.single.history.single.days, 10);
    await tapText(tester, 'Undo');
    expect(store.load().items.single.history, isEmpty);

    await tapText(tester, 'Done today');
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Average interval'), findsOneWidget);
  });

  testWidgets('edits into a countdown and deletes', (tester) async {
    final store = await pumpApp(
      tester,
      items: [item('a', date: CalendarDate(2026, 12, 25))],
    );
    await tapText(tester, 'Filter');
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Days until');
    await tapText(tester, 'Repeat every year');
    await tapText(tester, 'Save');
    expect(store.load().items.single.kind, CounterKind.until);
    expect(find.text('D-Day'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Delete');
    expect(store.load().items, isEmpty);
    expect(find.text('Nothing counted yet'), findsOneWidget);
  });

  testWidgets('moves an item to the front of the widget', (tester) async {
    final store = await pumpApp(
      tester,
      items: [
        item('a'),
        item('b', title: 'Second'),
      ],
    );
    await tapText(tester, 'Second');
    await tapText(tester, 'Show first on widget');
    expect(store.load().items.map((i) => i.id), ['b', 'a']);
  });

  testWidgets('follows midnight while open', (tester) async {
    await pumpApp(tester, items: [item('a')]);
    now = DateTime(2026, 12, 26, 0, 0, 2);
    await tester.pump(const Duration(hours: 17));
    expect(find.text('11'), findsOneWidget);
  });

  for (final locale in const [Locale('en'), Locale('ko')]) {
    testWidgets('fits a small screen with long text ($locale)', (tester) async {
      final long = locale.languageCode == 'ko'
          ? '정수기 필터를 마지막으로 교체하고 물탱크까지 깨끗하게 청소한 날'
          : 'Replaced the water purifier filter and cleaned the whole tank';
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: locale,
        items: [
          item(
            'a',
            title: long,
            date: CalendarDate(1900, 1, 1),
            alarmDays: const [36525],
            history: [
              ResetRecord(CalendarDate(1899, 1, 1), CalendarDate(1900, 1, 1)),
            ],
          ),
          item('b', title: long, kind: CounterKind.until),
        ],
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(long).first);
      await tester.pumpAndSettle();
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);

      // `pageBack` only knows the English tooltip.
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);
    });
  }

  test('reminders: skips a past time today and repeats yearly', () {
    final plan = planReminders(
      [
        item(
          'a',
          kind: CounterKind.until,
          date: CalendarDate(2000, 12, 25),
          alarmDays: const [0],
          repeatsYearly: true,
        ),
      ],
      now: DateTime(2026, 12, 25, 10),
      minuteOfDay: 9 * 60,
      korean: false,
    );
    expect(plan.map((r) => r.when), [
      DateTime(2027, 12, 25, 9),
      DateTime(2028, 12, 25, 9),
    ]);
  });

  test('widget numbers match the app on every day', () {
    final counter = item('a', kind: CounterKind.until);
    final today = CalendarDate(2026, 12, 25);
    final json = jsonDecode(widgetPayload([counter], today)) as Map;
    final numbers = ((json['items'] as List).single as Map)['numbers'] as List;
    expect(numbers, hasLength(widgetDays));
    expect(numbers[40], countDays(counter, today.addDays(40)));
  });

  test('unreadable data is set aside', () async {
    SharedPreferences.setMockInitialValues({AppStore.key: '{broken'});
    final prefs = await SharedPreferences.getInstance();
    expect(AppStore(prefs).load().items, isEmpty);
    expect(prefs.getString(AppStore.damagedKey), '{broken');
  });

  test('a repeated id keeps the first item and sets the data aside', () async {
    final text = jsonEncode({
      'items': [item('a').toJson(), item('a', title: 'Copy').toJson()],
    });
    SharedPreferences.setMockInitialValues({AppStore.key: text});
    final prefs = await SharedPreferences.getInstance();
    expect(AppStore(prefs).load().items.single.title, 'Filter');
    expect(prefs.getString(AppStore.damagedKey), text);
  });
}
