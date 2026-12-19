import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MaruWidgetsBundle: WidgetBundle {
    var body: some Widget {
        MaruLiveActivity()
        MaruWidget()
    }
}

// MARK: - Live Activity

struct MaruLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MaruAttributes.self) { context in
            HStack(spacing: 14) {
                Image(context.state.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.state.message)
                        .font(.headline)
                    (Text(context.state.endsAt, style: .time) + Text("までおるで"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .activityBackgroundTint(Color(red: 0.97, green: 0.95, blue: 0.93))
            .activitySystemActionForegroundColor(.orange)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(context.state.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 56, height: 56)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.state.message).font(.subheadline.weight(.semibold))
                        (Text(context.state.endsAt, style: .time) + Text("まで"))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                Image(context.state.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 24, height: 24)
                    .clipShape(Circle())
            } compactTrailing: {
                Text("マル")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.orange)
            } minimal: {
                Image(context.state.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 24, height: 24)
                    .clipShape(Circle())
            }
        }
    }
}

// MARK: - Widget (time based, self contained)

struct MaruEntry: TimelineEntry {
    let date: Date
    let imageName: String
    let message: String
}

struct MaruProvider: TimelineProvider {
    func placeholder(in context: Context) -> MaruEntry { entry(at: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (MaruEntry) -> Void) {
        completion(entry(at: Date()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<MaruEntry>) -> Void) {
        let now = Date()
        var entries: [MaruEntry] = []
        for offset in 0..<12 {
            let date = Calendar.current.date(byAdding: .hour, value: offset, to: now) ?? now
            entries.append(entry(at: date))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
    private func entry(at date: Date) -> MaruEntry {
        let m = MaruMood.current(at: date)
        return MaruEntry(date: date, imageName: m.imageName, message: m.message)
    }
}

struct MaruWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MaruEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("マル ・ \(entry.message)")
        case .accessoryCircular:
            Image(entry.imageName)
                .resizable()
                .scaledToFill()
                .clipShape(Circle())
        case .accessoryRectangular:
            HStack(spacing: 8) {
                Image(entry.imageName).resizable().scaledToFit().frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("マル").font(.headline)
                    Text(entry.message).font(.caption2).lineLimit(2)
                }
                Spacer(minLength: 0)
            }
        default:
            VStack(spacing: 6) {
                Image(entry.imageName).resizable().scaledToFit()
                Text(entry.message)
                    .font(.caption2.weight(.medium))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(10)
        }
    }
}

struct MaruWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MaruWidget", provider: MaruProvider()) { entry in
            MaruWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color(red: 0.97, green: 0.95, blue: 0.93)
                }
        }
        .configurationDisplayName("マル")
        .description("時間帯に合わせたマルがおるで")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}
