import 'package:daycounter_core/daycounter_core.dart';
import 'package:flutter/material.dart';

/// The two languages of the app.
extension Localized on BuildContext {
  bool get isKorean => Localizations.localeOf(this).languageCode == 'ko';

  String t(String en, String ko) => isKorean ? ko : en;

  String formatDate(CalendarDate date) =>
      MaterialLocalizations.of(this)
          .formatMediumDate(DateTime(date.year, date.month, date.day));
}

/// The words under the big number.
String countCaption(CounterKind kind, int number, {required bool korean}) {
  String t(String en, String ko) => korean ? ko : en;
  final one = number.abs() == 1;
  if (kind == CounterKind.since) {
    return number < 0
        ? t(one ? 'day to start' : 'days to start', '일 뒤 시작')
        : t(one ? 'day' : 'days', '일');
  }
  if (number == 0) return t('D-Day', '오늘');
  return number > 0
      ? t(one ? 'day left' : 'days left', '일 남음')
      : t(one ? 'day ago' : 'days ago', '일 지남');
}

String periodText(Period period, {required bool korean}) {
  String part(int n, String one, String many, String ko) =>
      korean ? '$n$ko' : '$n ${n == 1 ? one : many}';
  return [
    if (period.years > 0) part(period.years, 'year', 'years', '년'),
    if (period.months > 0) part(period.months, 'month', 'months', '개월'),
    part(period.days, 'day', 'days', '일'),
  ].join(' ');
}

/// How an alarm day is named in the editor and on the detail page.
String alarmDayLabel(CounterKind kind, int days, {required bool korean}) {
  if (kind == CounterKind.since) return korean ? '$days일' : 'Day $days';
  if (days == 0) return korean ? '당일' : 'On the day';
  return korean ? '$days일 전' : '$days ${days == 1 ? 'day' : 'days'} before';
}
