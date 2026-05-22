import WidgetKit
import SwiftUI

struct DevOpsRadioWidget: Widget {
    let kind: String = "DevOpsRadioWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WidgetProvider()) { entry in
            WidgetEntryView(entry: entry)
                .containerBackground(Color.voidBlack, for: .widget)
        }
        .configurationDisplayName("DevOpsRadio")
        .description("Live status + quick play/stop")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
