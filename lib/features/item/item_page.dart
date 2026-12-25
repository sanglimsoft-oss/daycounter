import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../state.dart';
import '../common/item_style.dart';
import '../edit/edit_page.dart';

class ItemPage extends ConsumerWidget {
  const ItemPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appProvider);
    final today = ref.watch(todayProvider);
    final index = data.items.indexWhere((item) => item.id == id);
    // Deleted while this page is closing.
    if (index < 0) return const Scaffold();
    final item = data.items[index];
    final theme = Theme.of(context);
    final controller = ref.read(appProvider.notifier);
    final number = countDays(item, today);
    final date = effectiveDate(item, today);
    final since = item.kind == CounterKind.since;
    final alarm = data.remindersEnabled ? nextAlarm(item, today) : null;
    final stats = HistoryStats.of(item.history);
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: context.t('Edit', '편집'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => EditPage(item: item)),
            ),
          ),
          IconButton(
            tooltip: context.t('Delete', '삭제'),
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, controller, item),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Icon(iconFor(item.icon), size: 32, color: Color(item.color)),
            const SizedBox(height: 8),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${number.abs()}',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 96,
                  fontWeight: FontWeight.w700,
                  color: Color(item.color),
                ),
              ),
            ),
            Text(
              countCaption(item.kind, number, korean: context.isKorean),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${context.formatDate(date)} · ${dDayLabel(item, today)}',
              textAlign: TextAlign.center,
            ),
            Text(
              periodText(Period.between(date, today), korean: context.isKorean),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (alarm != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${context.t('Next reminder', '다음 알림')}: '
                  '${context.formatDate(alarm.date)} · '
                  '${alarmDayLabel(item.kind, alarm.days, korean: context.isKorean)}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 24),
            if (since) ...[
              FilledButton.icon(
                onPressed: item.date.isBefore(today)
                    ? () => _reset(context, controller, item, today)
                    : null,
                icon: const Icon(Icons.check),
                label: Text(context.t('Done today', '오늘 했음')),
              ),
              TextButton(
                onPressed: item.date.isBefore(today)
                    ? () => _resetOn(context, controller, item, today)
                    : null,
                child: Text(context.t('Done on another day', '다른 날 했음')),
              ),
            ],
            if (index > 0)
              OutlinedButton.icon(
                onPressed: () => controller.move(index, 0),
                icon: const Icon(Icons.vertical_align_top),
                label: Text(context.t('Show first on widget', '위젯 맨 앞에 표시')),
              ),
            if (since) ..._history(context, controller, item, stats),
          ],
        ),
      ),
    );
  }

  List<Widget> _history(
    BuildContext context,
    AppController controller,
    CounterItem item,
    HistoryStats? stats,
  ) {
    final theme = Theme.of(context);
    String days(int n) => context.t('$n ${n == 1 ? 'day' : 'days'}', '$n일');
    Widget stat(String label, String value) => ListTile(
      dense: true,
      title: Text(label),
      trailing: Text(value, style: theme.textTheme.titleMedium),
    );
    return [
      const SizedBox(height: 24),
      Text(context.t('History', '이력'), style: theme.textTheme.titleMedium),
      if (stats == null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            context.t(
              'The average interval appears after the first reset.',
              '처음 초기화하면 평균 간격이 표시됩니다.',
            ),
          ),
        )
      else ...[
        stat(
          context.t('Average interval', '평균 간격'),
          context.t(
            '${_oneDecimal(stats.average)} days',
            '${_oneDecimal(stats.average)}일',
          ),
        ),
        stat(context.t('Longest', '가장 길게'), days(stats.longest)),
        stat(context.t('Shortest', '가장 짧게'), days(stats.shortest)),
        const Divider(),
        for (var i = item.history.length - 1; i >= 0; i--)
          ListTile(
            title: Text(days(item.history[i].days)),
            subtitle: Text(
              '${context.formatDate(item.history[i].start)} – '
              '${context.formatDate(item.history[i].end)}',
            ),
            trailing: IconButton(
              tooltip: context.t('Delete record', '기록 삭제'),
              icon: const Icon(Icons.close),
              onPressed: () => controller.replace(
                item.copyWith(history: [...item.history]..removeAt(i)),
              ),
            ),
          ),
      ],
    ];
  }

  Future<void> _reset(
    BuildContext context,
    AppController controller,
    CounterItem item,
    CalendarDate on,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.t('Reset. The count starts again.', '초기화했습니다.');
    final undo = context.t('Undo', '되돌리기');
    await controller.replace(item.reset(on));
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: undo,
            onPressed: () => controller.replace(item),
          ),
        ),
      );
  }

  Future<void> _resetOn(
    BuildContext context,
    AppController controller,
    CounterItem item,
    CalendarDate today,
  ) async {
    DateTime local(CalendarDate d) => DateTime(d.year, d.month, d.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: local(today),
      firstDate: local(item.date.addDays(1)),
      lastDate: local(today),
    );
    if (picked == null || !context.mounted) return;
    await _reset(context, controller, item, CalendarDate.of(picked));
  }

  Future<void> _delete(
    BuildContext context,
    AppController controller,
    CounterItem item,
  ) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.t('Delete this item?', '이 항목을 삭제할까요?')),
        content: Text(
          context.t('Its history is deleted too.', '이력도 함께 삭제됩니다.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t('Cancel', '취소')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.t('Delete', '삭제')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    navigator.pop();
    await controller.remove(item.id);
  }
}

String _oneDecimal(double value) => value == value.roundToDouble()
    ? '${value.round()}'
    : value.toStringAsFixed(1);
