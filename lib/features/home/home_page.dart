import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/app_info.dart';
import '../../core/l10n.dart';
import '../../state.dart';
import '../common/item_style.dart';
import '../edit/edit_page.dart';
import '../item/item_page.dart';
import '../settings/settings_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(appProvider).items;
    final today = ref.watch(todayProvider);
    final add = context.t('Add', '추가');
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t(AppInfo.nameEn, AppInfo.nameKo)),
        actions: [
          IconButton(
            tooltip: context.t('Settings', '설정'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _push(context, const SettingsPage()),
          ),
        ],
      ),
      bottomNavigationBar: ActionDock(
        action: ActionDot(
          icon: Icons.add,
          tooltip: add,
          onPressed: () => _push(context, const EditPage()),
        ),
        title: add,
        onTap: () => _push(context, const EditPage()),
      ),
      body: SafeArea(
        bottom: false,
        child: items.isEmpty
            ? const _Empty()
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  SlGap.m,
                  SlGap.s,
                  SlGap.m,
                  0,
                ),
                buildDefaultDragHandles: false,
                itemCount: items.length,
                onReorderItem: ref.read(appProvider.notifier).move,
                itemBuilder: (context, index) =>
                    ReorderableDelayedDragStartListener(
                      key: ValueKey(items[index].id),
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: SlGap.s),
                        // The first item is the one the widget leads with.
                        child: _ItemCard(items[index], today, lead: index == 0),
                      ),
                    ),
              ),
      ),
    );
  }
}

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SlGap.xl),
        child: Column(
          children: [
            Text(
              context.t('Nothing counted yet', '아직 항목이 없습니다'),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SlGap.s),
            Text(
              context.t(
                'Add something to see the days since you last did it, or the '
                    'days left until a date.',
                '마지막으로 한 지 며칠 됐는지, 또는 목표일까지 며칠 남았는지 볼 항목을 '
                    '추가하세요.',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard(this.item, this.today, {required this.lead});

  final CounterItem item;
  final CalendarDate today;

  /// Shows the number large and centered.
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final number = countDays(item, today);
    final caption = countCaption(item.kind, number, korean: context.isKorean);
    final icon = Icon(iconFor(item.icon), color: Color(item.color));
    final align = lead ? TextAlign.center : TextAlign.start;
    final title = Text(
      item.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: theme.textTheme.titleMedium,
    );
    final date = Text(
      context.formatDate(effectiveDate(item, today)),
      textAlign: align,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    return Card(
      child: InkWell(
        onTap: () => _push(context, ItemPage(item.id)),
        child: Padding(
          padding: const EdgeInsets.all(SlGap.m),
          child: lead
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    icon,
                    const SizedBox(height: SlGap.xs),
                    title,
                    HeroNumber('${number.abs()}', caption: caption),
                    date,
                  ],
                )
              : Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${number.abs()}',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w200,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: SlGap.s),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          title,
                          Text(caption, style: theme.textTheme.labelMedium),
                          date,
                        ],
                      ),
                    ),
                    const SizedBox(width: SlGap.s),
                    icon,
                  ],
                ),
        ),
      ),
    );
  }
}
