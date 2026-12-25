import 'dart:convert';

import 'package:daycounter_core/daycounter_core.dart';

/// Days of numbers handed to the home screen widget, so that it changes at
/// midnight without the app running.
const widgetDays = 366;

/// No widget size shows more rows than this.
const widgetItems = 6;

String widgetPayload(List<CounterItem> items, CalendarDate today) => jsonEncode(
  {
    'version': 1,
    'items': [
      for (final item in items.take(widgetItems))
        {
          'title': item.title,
          'color': item.color,
          'kind': item.kind.name,
          'start': today.toString(),
          'numbers': [
            for (final entry in widgetTimeline(item, today, length: widgetDays))
              entry.number,
          ],
        },
    ],
  },
);
