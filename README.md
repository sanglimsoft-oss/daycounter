# Day Count Widget

Open-source app by SanglimSoft for iOS and Android. 한국어 이름: 날짜 카운터 & 위젯

See at a glance how many days it has been since you last did something, or how
many are left until a date. No ads, no account, no network: everything stays on
the device.

| Counters | History | Editing |
|---|---|---|
| <img src="docs/home.png" width="240" alt="Days since and days left for each item"> | <img src="docs/item.png" width="240" alt="One item with its intervals and history"> | <img src="docs/edit.png" width="240" alt="Editing the name, date, reminders, icon and color"> |

## Features

- Items with a name, icon and color, counting up from a date or down to one
- "Done today" resets a count and keeps the history, with the average, longest
  and shortest interval
- Yearly repeating countdowns, and counting the start date as day 1
- Upcoming 100-day marks and anniversaries for counts from a date
- Reminders after or before a chosen number of days
- Home screen widgets on iOS and Android that change at midnight
- English and Korean, light and dark

## Layout

- `lib/` — the Flutter app
- `packages/daycounter_core/` — date and item logic, in pure Dart
- `ios/DayCountWidget/` — the WidgetKit extension
- `android/app/src/main/kotlin/` — the Android widget

## Build

Needs Flutter 3.47 or later, and iOS 15 or later on Apple devices.

```sh
flutter pub get
flutter run
```

To run on an iOS device, select your own team for the `Runner` and
`DayCountWidget` targets in Xcode and register the app group
`group.app.daycounter` (or rename it in both entitlement files,
`lib/data/services.dart` and `DayCountWidget.swift`).

```sh
flutter test
(cd packages/daycounter_core && dart test)
```

## License

Apache-2.0. The SanglimSoft name, the app name and the icons are not included; see `NOTICE`.
