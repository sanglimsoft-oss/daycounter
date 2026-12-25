import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../state.dart';

/// How to put the widget on the home screen.
class WidgetGuide extends ConsumerStatefulWidget {
  const WidgetGuide({super.key});

  @override
  ConsumerState<WidgetGuide> createState() => _WidgetGuideState();
}

class _WidgetGuideState extends ConsumerState<WidgetGuide> {
  var _canPin = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final canPin = await ref.read(homeWidgetProvider).canPin();
      if (mounted) setState(() => _canPin = canPin);
    } catch (error) {
      debugPrint('widget pin check failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final steps = ios
        ? context.t(
            'Touch and hold an empty part of the home screen, tap Edit, then '
                'Add Widget, and choose this app.',
            '홈 화면의 빈 곳을 길게 누르고 편집 → 위젯 추가에서 이 앱을 고르세요.',
          )
        : context.t(
            'Touch and hold an empty part of the home screen, tap Widgets, and '
                'drag this app\'s widget out.',
            '홈 화면의 빈 곳을 길게 누르고 위젯에서 이 앱의 위젯을 끌어다 놓으세요.',
          );
    final order = context.t(
      'The widget shows the items at the top of the list. Touch and hold an '
          'item to reorder.',
      '위젯에는 목록 위쪽 항목이 표시됩니다. 항목을 길게 누르면 순서를 바꿀 수 있습니다.',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const Icon(Icons.widgets_outlined),
          title: Text(context.t('Home screen widget', '홈 화면 위젯')),
          subtitle: Text('$steps\n\n$order'),
        ),
        if (_canPin)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: OutlinedButton.icon(
              onPressed: () => ref.read(homeWidgetProvider).pin(),
              icon: const Icon(Icons.add_to_home_screen),
              label: Text(context.t('Add widget', '위젯 추가')),
            ),
          ),
      ],
    );
  }
}
