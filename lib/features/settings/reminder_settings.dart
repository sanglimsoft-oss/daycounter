import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../state.dart';

class ReminderSettings extends ConsumerStatefulWidget {
  const ReminderSettings({super.key});

  @override
  ConsumerState<ReminderSettings> createState() => _ReminderSettingsState();
}

class _ReminderSettingsState extends ConsumerState<ReminderSettings> {
  late final AppLifecycleListener _lifecycle;
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    // The user may come back from the system settings.
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      final allowed = await ref.read(remindersProvider).isAllowed();
      if (mounted) setState(() => _allowed = allowed);
    } catch (error) {
      debugPrint('notification status failed: $error');
    }
  }

  Future<void> _request() async {
    final messenger = ScaffoldMessenger.of(context);
    // `ref` is gone if the page closes while the system dialog is up.
    final controller = ref.read(appProvider.notifier);
    final hint = context.t(
      'Allow notifications for this app in the system settings.',
      '시스템 설정에서 이 앱의 알림을 허용하세요.',
    );
    try {
      final allowed = await ref.read(remindersProvider).requestPermission();
      if (mounted) setState(() => _allowed = allowed);
      if (!allowed) messenger.showSnackBar(SnackBar(content: Text(hint)));
      if (allowed) await controller.sync();
    } catch (error) {
      debugPrint('notification permission failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appProvider);
    final controller = ref.read(appProvider.notifier);
    final time = TimeOfDay(
      hour: data.reminderMinute ~/ 60,
      minute: data.reminderMinute % 60,
    );
    return Column(
      children: [
        SwitchListTile(
          title: Text(context.t('Reminders', '알림')),
          subtitle: Text(
            context.t(
              'Notify on the days chosen for each item.',
              '항목마다 고른 날에 알려 줍니다.',
            ),
          ),
          value: data.remindersEnabled,
          onChanged: (on) async {
            await controller.setReminders(enabled: on);
            // Ask only if some item already has a reminder.
            final used = data.items.any((item) => item.alarmDays.isNotEmpty);
            if (on && used && _allowed != true && mounted) await _request();
          },
        ),
        if (data.remindersEnabled) ...[
          ListTile(
            title: Text(context.t('Reminder time', '알림 시각')),
            trailing: Text(
              time.format(context),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (picked != null) {
                await controller.setReminders(
                  minute: picked.hour * 60 + picked.minute,
                );
              }
            },
          ),
          if (_allowed == false &&
              data.items.any((item) => item.alarmDays.isNotEmpty))
            ListTile(
              leading: const Icon(Icons.notifications_off_outlined),
              title: Text(
                context.t('Notifications are not allowed', '알림이 허용되지 않았습니다'),
              ),
              subtitle: Text(context.t('Tap to allow', '눌러서 허용')),
              onTap: _request,
            ),
        ],
      ],
    );
  }
}
