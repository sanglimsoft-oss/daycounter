import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminder_plan.dart';

/// Local notifications of the system.
abstract interface class Reminders {
  Future<bool> isAllowed();
  Future<bool> requestPermission();

  /// Replaces every pending notification with [plan].
  Future<void> replace(List<PlannedReminder> plan);
}

/// The home screen widget.
abstract interface class HomeScreenWidget {
  Future<void> push(String payload);
  Future<bool> canPin();
  Future<void> pin();
}

class SystemReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> isAllowed() async {
    await _init();
    if (Platform.isAndroid) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    if (Platform.isAndroid) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> replace(List<PlannedReminder> plan) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    for (final (id, reminder) in plan.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        // The local time, as an absolute instant.
        scheduledDate: tz.TZDateTime.from(reminder.when.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('reminders', 'Reminders'),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

class SystemHomeScreenWidget implements HomeScreenWidget {
  static const appGroup = 'group.app.daycounter';
  static const iosKind = 'DayCountWidget';
  // applicationId 와 코드 패키지가 달라 전체 클래스명으로 지정한다.
  static const androidProvider = 'app.daycounter.DayCountWidgetProvider';
  static const dataKey = 'payload';

  @override
  Future<void> push(String payload) async {
    if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroup);
    await HomeWidget.saveWidgetData<String>(dataKey, payload);
    await HomeWidget.updateWidget(
      iOSName: iosKind,
      qualifiedAndroidName: androidProvider,
    );
  }

  @override
  Future<bool> canPin() async =>
      Platform.isAndroid &&
      (await HomeWidget.isRequestPinWidgetSupported() ?? false);

  @override
  Future<void> pin() =>
      HomeWidget.requestPinWidget(qualifiedAndroidName: androidProvider);
}
