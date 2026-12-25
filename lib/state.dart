import 'dart:async';

import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/app_data.dart';
import 'data/reminder_plan.dart';
import 'data/services.dart';
import 'data/widget_payload.dart';

final storeProvider = Provider<AppStore>((ref) => throw UnimplementedError());
final remindersProvider = Provider<Reminders>((ref) => SystemReminders());
final homeWidgetProvider = Provider<HomeScreenWidget>(
  (ref) => SystemHomeScreenWidget(),
);
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The user's local date; follows midnight while the app is open.
class Today extends Notifier<CalendarDate> {
  Timer? _timer;

  @override
  CalendarDate build() {
    ref.onDispose(() => _timer?.cancel());
    return _read();
  }

  void refresh() => state = _read();

  CalendarDate _read() {
    final now = ref.read(clockProvider)();
    _timer?.cancel();
    _timer = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now) +
          const Duration(seconds: 1),
      refresh,
    );
    return CalendarDate.of(now);
  }
}

final todayProvider = NotifierProvider<Today, CalendarDate>(Today.new);

class AppController extends Notifier<AppData> {
  Future<void> _syncing = Future.value();

  @override
  AppData build() => ref.read(storeProvider).load();

  Future<void> add(CounterItem item) =>
      _save(state.copyWith(items: [...state.items, item]));

  Future<void> replace(CounterItem item) => _save(
    state.copyWith(
      items: [for (final old in state.items) old.id == item.id ? item : old],
    ),
  );

  Future<void> remove(String id) => _save(
    state.copyWith(
      items: [
        for (final item in state.items)
          if (item.id != id) item,
      ],
    ),
  );

  /// Moves the item at [from] so that it ends up at [to].
  Future<void> move(int from, int to) {
    final items = [...state.items];
    items.insert(to, items.removeAt(from));
    return _save(state.copyWith(items: items));
  }

  Future<void> setReminders({bool? enabled, int? minute}) =>
      _save(state.copyWith(remindersEnabled: enabled, reminderMinute: minute));

  Future<void> _save(AppData data) async {
    state = data;
    await ref.read(storeProvider).save(data);
    unawaited(sync());
  }

  /// Brings the widgets and pending notifications up to date, one run at a
  /// time. A failure there never blocks the app.
  Future<void> sync() => _syncing = _syncing.then((_) => _sync());

  Future<void> _sync() async {
    if (!ref.mounted) return;
    final data = state;
    final now = ref.read(clockProvider)();
    // The same choice as the app: the first of its two languages on the device.
    final language = PlatformDispatcher.instance.locales
        .map((locale) => locale.languageCode)
        .firstWhere((code) => code == 'en' || code == 'ko', orElse: () => 'en');
    final korean = language == 'ko';
    final widget = ref.read(homeWidgetProvider);
    final reminders = ref.read(remindersProvider);
    try {
      await widget.push(widgetPayload(data.items, CalendarDate.of(now)));
    } catch (error) {
      debugPrint('widget update failed: $error');
    }
    try {
      await reminders.replace(
        data.remindersEnabled
            ? planReminders(
                data.items,
                now: now,
                minuteOfDay: data.reminderMinute,
                korean: korean,
              )
            : const [],
      );
    } catch (error) {
      debugPrint('reminder scheduling failed: $error');
    }
  }
}

final appProvider = NotifierProvider<AppController, AppData>(AppController.new);
