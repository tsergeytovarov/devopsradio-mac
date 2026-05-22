import SwiftUI
import WidgetKit

struct WidgetEntryView: View {
    let entry: WidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DevOpsRadio")
                .font(BrutalFont.title)
                .foregroundStyle(Color.brutalGreen)
            Text(entry.source != nil ? "LIVE" : "OFF")
                .font(BrutalFont.body)
                .foregroundStyle(entry.source != nil ? Color.brutalGreen : Color.brutalMuted)
            if let n = entry.source?.listeners {
                Text("\(n) listeners")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
            }
            Spacer()
            Text("(buttons in Phase 4)")
                .font(BrutalFont.label)
                .foregroundStyle(Color.brutalMuted)
        }
        .padding(10)
        .foregroundStyle(Color.white)
    }
}
