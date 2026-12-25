import 'dart:convert';

import 'package:daycounter_core/daycounter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app stores. Immutable.
class AppData {
  const AppData({
    this.items = const [],
    this.remindersEnabled = true,
    this.reminderMinute = 9 * 60,
  });

  /// In the order shown; the widgets take the first ones.
  final List<CounterItem> items;
  final bool remindersEnabled;

  /// Minutes after midnight.
  final int reminderMinute;

  AppData copyWith({
    List<CounterItem>? items,
    bool? remindersEnabled,
    int? reminderMinute,
  }) => AppData(
    items: items ?? this.items,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    reminderMinute: reminderMinute ?? this.reminderMinute,
  );
}

class AppStore {
  AppStore(this._prefs);

  static const key = 'data';

  /// Where unreadable data is set aside before it would be overwritten.
  static const damagedKey = 'data.damaged';

  final SharedPreferences _prefs;

  AppData load() {
    final text = _prefs.getString(key);
    if (text == null) return const AppData();
    var damaged = false;
    var data = const AppData();
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      final items = <CounterItem>[];
      final ids = <String>{};
      for (final entry in json['items']! as List<Object?>) {
        try {
          final item = CounterItem.fromJson(entry);
          // The list is keyed by id, so a repeated one cannot be shown.
          if (ids.add(item.id)) {
            items.add(item);
          } else {
            damaged = true;
          }
        } on FormatException {
          damaged = true;
        }
      }
      final minute = json['reminderMinute'];
      data = AppData(
        items: items,
        remindersEnabled: json['remindersEnabled'] != false,
        reminderMinute: minute is int && minute >= 0 && minute < 24 * 60
            ? minute
            : data.reminderMinute,
      );
    } on FormatException {
      damaged = true;
    } on TypeError {
      damaged = true;
    }
    if (damaged) _prefs.setString(damagedKey, text);
    return data;
  }

  Future<void> save(AppData data) => _prefs.setString(
    key,
    jsonEncode({
      'items': [for (final item in data.items) item.toJson()],
      'remindersEnabled': data.remindersEnabled,
      'reminderMinute': data.reminderMinute,
    }),
  );
}
