import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../state.dart';
import '../common/item_style.dart';

class EditPage extends ConsumerStatefulWidget {
  const EditPage({super.key, this.item});

  /// `null` adds a new item.
  final CounterItem? item;

  @override
  ConsumerState<EditPage> createState() => _EditPageState();
}

class _EditPageState extends ConsumerState<EditPage> {
  late final _title = TextEditingController(text: widget.item?.title);
  late var _kind = widget.item?.kind ?? CounterKind.since;
  late CalendarDate _date = widget.item?.date ?? ref.read(todayProvider);
  late var _icon = widget.item?.icon ?? itemIcons.keys.first;
  late var _color = widget.item?.color ?? itemColors.first;
  late var _alarms = {...?widget.item?.alarmDays};
  late var _countStartDay = widget.item?.countStartDay ?? false;
  late var _yearly = widget.item?.repeatsYearly ?? false;
  var _saving = false;

  bool get _since => _kind == CounterKind.since;

  /// History survives only while the item keeps counting up.
  List<ResetRecord> get _history =>
      _since ? widget.item?.history ?? const [] : const [];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final controller = ref.read(appProvider.notifier);
    final reminders = ref.read(remindersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final denied = context.t(
      'Saved. Allow notifications in the system settings to get reminders.',
      '저장했습니다. 알림을 받으려면 시스템 설정에서 알림을 허용하세요.',
    );
    final old = widget.item;
    final item = CounterItem(
      id: old?.id ?? '${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      kind: _kind,
      date: _date,
      icon: _icon,
      color: _color,
      alarmDays: _alarms,
      countStartDay: _since && _countStartDay,
      repeatsYearly: !_since && _yearly,
      history: _history,
    );
    // Permission is asked only when a reminder is turned on.
    var refused = false;
    if (_alarms.isNotEmpty && ref.read(appProvider).remindersEnabled) {
      try {
        refused =
            !await reminders.isAllowed() &&
            !await reminders.requestPermission();
      } catch (error) {
        debugPrint('notification permission failed: $error');
      }
    }
    await (old == null ? controller.add(item) : controller.replace(item));
    if (refused) messenger.showSnackBar(SnackBar(content: Text(denied)));
    // The user may have gone back already; do not pop the page underneath.
    if (route?.isCurrent ?? false) navigator.pop();
  }

  void _setKind(CounterKind kind) {
    if (kind == _kind) return;
    final today = ref.read(todayProvider);
    setState(() {
      _kind = kind;
      // The alarm days mean something else for the other direction.
      _alarms = kind == widget.item?.kind ? {...widget.item!.alarmDays} : {};
      if (_since && _date.isAfter(today)) _date = today;
    });
  }

  Future<void> _pickDate() async {
    DateTime local(CalendarDate d) => DateTime(d.year, d.month, d.day);
    final today = ref.read(todayProvider);
    var first = _history.isEmpty ? CalendarDate(1900, 1, 1) : _history.last.end;
    var last = _since ? today : CalendarDate(2199, 12, 31);
    if (_date.isBefore(first)) first = _date;
    if (_date.isAfter(last)) last = _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: local(_date),
      firstDate: local(first),
      lastDate: local(last),
    );
    if (picked != null && mounted) {
      setState(() => _date = CalendarDate.of(picked));
    }
  }

  Future<void> _customAlarm() async {
    final days = await showDialog<int>(
      context: context,
      builder: (_) => _DaysDialog(lowest: _since ? 1 : 0),
    );
    if (days != null && mounted) setState(() => _alarms.add(days));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final korean = context.isKorean;
    final presets = <int>{
      ...(_since ? const [7, 30, 100, 365] : const [0, 1, 7, 30]),
      ..._alarms,
    }.toList()..sort();
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: theme.textTheme.titleSmall),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item == null
              ? context.t('New item', '새 항목')
              : context.t('Edit item', '항목 편집'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _title,
                autofocus: widget.item == null,
                maxLength: 60,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(labelText: context.t('Name', '이름')),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              SegmentedButton<CounterKind>(
                segments: [
                  ButtonSegment(
                    value: CounterKind.since,
                    label: Text(context.t('Days since', '지난 날')),
                  ),
                  ButtonSegment(
                    value: CounterKind.until,
                    label: Text(context.t('Days until', '남은 날')),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (value) => _setKind(value.single),
              ),
              if (!_since && (widget.item?.history.isNotEmpty ?? false))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    context.t(
                      'Saving as a countdown deletes the history.',
                      '남은 날로 저장하면 이력이 삭제됩니다.',
                    ),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(
                  _since
                      ? context.t('Start date', '시작일')
                      : context.t('Target date', '목표일'),
                ),
                subtitle: Text(context.formatDate(_date)),
                onTap: _pickDate,
              ),
              if (_since)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    context.t('Count the start date as day 1', '시작일을 1일로 세기'),
                  ),
                  value: _countStartDay,
                  onChanged: (v) => setState(() => _countStartDay = v),
                )
              else
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('Repeat every year', '매년 반복')),
                  value: _yearly,
                  onChanged: (v) => setState(() => _yearly = v),
                ),
              heading(context.t('Remind me', '알림')),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final days in presets)
                    FilterChip(
                      label: Text(alarmDayLabel(_kind, days, korean: korean)),
                      selected: _alarms.contains(days),
                      onSelected: (on) => setState(
                        () => on ? _alarms.add(days) : _alarms.remove(days),
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: Text(context.t('Other', '직접 입력')),
                    onPressed: _customAlarm,
                  ),
                ],
              ),
              heading(context.t('Icon', '아이콘')),
              Wrap(
                children: [
                  for (final entry in itemIcons.entries)
                    IconButton(
                      tooltip: entry.key,
                      isSelected: _icon == entry.key,
                      style: IconButton.styleFrom(
                        backgroundColor: _icon == entry.key
                            ? theme.colorScheme.secondaryContainer
                            : null,
                        foregroundColor: _icon == entry.key
                            ? theme.colorScheme.onSecondaryContainer
                            : null,
                      ),
                      icon: Icon(entry.value),
                      onPressed: () => setState(() => _icon = entry.key),
                    ),
                ],
              ),
              heading(context.t('Color', '색')),
              Wrap(
                children: [
                  for (final (i, color) in itemColors.indexed)
                    IconButton(
                      tooltip: context.t('Color ${i + 1}', '색 ${i + 1}'),
                      isSelected: _color == color,
                      icon: Icon(
                        _color == color ? Icons.check_circle : Icons.circle,
                        color: Color(color),
                      ),
                      onPressed: () => setState(() => _color = color),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _title.text.trim().isEmpty ? null : _save,
                child: Text(context.t('Save', '저장')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DaysDialog extends StatefulWidget {
  const _DaysDialog({required this.lowest});

  final int lowest;

  @override
  State<_DaysDialog> createState() => _DaysDialogState();
}

class _DaysDialogState extends State<_DaysDialog> {
  final _text = TextEditingController();

  int? get _days {
    final days = int.tryParse(_text.text);
    return days == null ||
            days < widget.lowest ||
            days > CounterItem.maxAlarmDays
        ? null
        : days;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.t('Number of days', '일수')),
      scrollable: true,
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.t('Cancel', '취소')),
        ),
        TextButton(
          onPressed: _days == null ? null : () => Navigator.pop(context, _days),
          child: Text(context.t('Add', '추가')),
        ),
      ],
    );
  }
}
