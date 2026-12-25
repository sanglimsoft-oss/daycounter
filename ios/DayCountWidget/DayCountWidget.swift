import SwiftUI
import WidgetKit

/// One item as handed over by the app: one number per day from `start`.
struct StoredItem: Decodable {
    let title: String
    let color: UInt32
    let kind: String
    let start: String
    let numbers: [Int]
}

private struct Payload: Decodable {
    let items: [StoredItem]
}

struct DayCountRow {
    let title: String
    let color: Color
    /// `nil` when the handed-over days have run out.
    let number: Int?
    let caption: String
}

// The same choice as the app: the first of its two languages on the device.
private let korean =
    Locale.preferredLanguages.first { $0.hasPrefix("en") || $0.hasPrefix("ko") }?
    .hasPrefix("ko") ?? false

private func t(_ en: String, _ ko: String) -> String { korean ? ko : en }

/// The same words as under the number in the app.
private func caption(kind: String, number: Int) -> String {
    let one = abs(number) == 1
    if kind == "since" {
        return number < 0
            ? t(one ? "day to start" : "days to start", "일 뒤 시작")
            : t(one ? "day" : "days", "일")
    }
    if number == 0 { return t("D-Day", "오늘") }
    return number > 0
        ? t(one ? "day left" : "days left", "일 남음")
        : t(one ? "day ago" : "days ago", "일 지남")
}

private enum Store {
    static let appGroup = "group.app.daycounter"
    static let dataKey = "payload"

    static func items() -> [StoredItem] {
        guard
            let text = UserDefaults(suiteName: appGroup)?.string(forKey: dataKey),
            let payload = try? JSONDecoder().decode(Payload.self, from: Data(text.utf8))
        else { return [] }
        return payload.items
    }

    static func rows(_ items: [StoredItem], on date: Date) -> [DayCountRow] {
        // The app writes Gregorian dates whatever the device calendar is.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return items.map { item in
            let parts = item.start.split(separator: "-").compactMap { Int($0) }
            var number: Int?
            if parts.count == 3,
                let start = calendar.date(
                    from: DateComponents(year: parts[0], month: parts[1], day: parts[2])),
                let index = calendar.dateComponents(
                    [.day], from: start, to: calendar.startOfDay(for: date)
                ).day,
                item.numbers.indices.contains(index)
            {
                number = item.numbers[index]
            }
            return DayCountRow(
                title: item.title,
                color: Color(
                    red: Double((item.color >> 16) & 0xFF) / 255,
                    green: Double((item.color >> 8) & 0xFF) / 255,
                    blue: Double(item.color & 0xFF) / 255),
                number: number,
                caption: number.map { caption(kind: item.kind, number: $0) }
                    ?? t("Open the app", "앱을 열어 주세요"))
        }
    }
}

struct DayCountEntry: TimelineEntry {
    let date: Date
    let rows: [DayCountRow]
}

struct DayCountProvider: TimelineProvider {
    private var sample: DayCountEntry {
        DayCountEntry(
            date: Date(),
            rows: [
                DayCountRow(
                    title: t("Water filter", "정수기 필터"), color: .blue, number: 42,
                    caption: t("days", "일"))
            ])
    }

    func placeholder(in context: Context) -> DayCountEntry { sample }

    func getSnapshot(in context: Context, completion: @escaping (DayCountEntry) -> Void) {
        let items = Store.items()
        if context.isPreview && items.isEmpty {
            completion(sample)
        } else {
            completion(DayCountEntry(date: Date(), rows: Store.rows(items, on: Date())))
        }
    }

    /// Now and every midnight of the next two weeks.
    func getTimeline(in context: Context, completion: @escaping (Timeline<DayCountEntry>) -> Void) {
        let items = Store.items()
        let now = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let midnights = (1...14).compactMap {
            calendar.date(byAdding: .day, value: $0, to: today)
        }
        let entries = ([now] + midnights).map {
            DayCountEntry(date: $0, rows: Store.rows(items, on: $0))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct DayCountView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DayCountEntry

    var body: some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(.background, for: .widget)
        } else {
            content.padding().background(Color(.systemBackground))
        }
    }

    private var rowCount: Int {
        switch family {
        case .systemSmall: return 1
        case .systemMedium: return 3
        default: return 6
        }
    }

    @ViewBuilder private var content: some View {
        if entry.rows.isEmpty {
            Text(t("Add an item in the app", "앱에서 항목을 추가하세요"))
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if family == .systemSmall {
            large(entry.rows[0])
        } else {
            VStack(spacing: 6) {
                ForEach(Array(entry.rows.prefix(rowCount).enumerated()), id: \.offset) {
                    row($0.element)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    private func large(_ item: DayCountRow) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title).font(.footnote).lineLimit(2)
            Spacer(minLength: 0)
            if let number = item.number {
                Text(String(abs(number)))
                    .font(.system(size: 44, weight: .bold))
                    .foregroundColor(item.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
            }
            Text(item.caption).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func row(_ item: DayCountRow) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(item.title).font(.subheadline).lineLimit(1)
            Spacer(minLength: 4)
            if let number = item.number {
                Text(String(abs(number)))
                    .font(.title3.bold())
                    .foregroundColor(item.color)
            }
            Text(item.caption).font(.caption2).foregroundColor(.secondary).lineLimit(1)
        }
    }
}

@main
struct DayCountWidget: Widget {
    /// Same as `SystemHomeScreenWidget.iosKind` in the app.
    static let kind = "DayCountWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: DayCountProvider()) { entry in
            DayCountView(entry: entry)
        }
        .configurationDisplayName(t("Day Count", "날짜 카운터"))
        .description(t("Days since or until your items.", "항목의 지난 날과 남은 날."))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
