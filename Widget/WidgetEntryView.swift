import SwiftUI
import WidgetKit

struct WidgetEntryView: View {
    let entry: WidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemMedium:
            medium
        default:
            small
        }
    }

    // MARK: - Small (~170×170pt)
    private var small: some View {
        VStack(alignment: .leading, spacing: 10) {
            statusRow
            Divider().background(Color.brutalBorder)
            toggleButton
            Spacer(minLength: 0)
            brand
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(Color.white)
    }

    // MARK: - Medium (~340×170pt)
    private var medium: some View {
        VStack(alignment: .leading, spacing: 10) {
            statusRow
            Divider().background(Color.brutalBorder)
            toggleButton
            Spacer(minLength: 0)
            brand
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(Color.white)
    }

    // MARK: - Pieces
    private var statusRow: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(isLive ? Color.brutalGreen : Color.brutalMuted)
                .frame(width: 8, height: 8)
            Text(isLive ? "LIVE" : "OFF")
                .font(family == .systemSmall ? BrutalFont.body : BrutalFont.title)
                .foregroundStyle(isLive ? Color.brutalGreen : Color.brutalMuted)
                .lineLimit(1)
            Spacer(minLength: 4)
            // For small we drop the "listener" word and show just the number.
            // For medium we keep the full plural-aware string + uptime.
            if family == .systemSmall {
                if let n = entry.source?.listeners {
                    Text("\(n)")
                        .font(BrutalFont.label)
                        .foregroundStyle(Color.brutalMuted)
                        .monospacedDigit()
                } else {
                    Text("—")
                        .font(BrutalFont.label)
                        .foregroundStyle(Color.brutalMuted)
                }
            } else {
                if let n = entry.source?.listeners {
                    Text("\(n) listener")
                        .font(BrutalFont.label)
                        .foregroundStyle(Color.brutalMuted)
                        .lineLimit(1)
                } else {
                    Text("—")
                        .font(BrutalFont.label)
                        .foregroundStyle(Color.brutalMuted)
                }
                if let uptime = uptimeString {
                    Text(uptime)
                        .font(BrutalFont.label)
                        .foregroundStyle(Color.brutalMuted)
                        .monospacedDigit()
                }
            }
        }
    }

    private var toggleButton: some View {
        Link(destination: URL(string: "devopsradiomac://toggle")!) {
            Image(systemName: "playpause.fill")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.brutalGreen)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Color.elevateBlack)
                .brutalBorder(color: Color.brutalGreen)
                .accessibilityLabel("Play / Stop")
        }
    }

    private var brand: some View {
        HStack(spacing: 0) {
            Text("> ").foregroundStyle(Color.brutalGreen)
            Text("DevOpsRadio").foregroundStyle(Color.brutalMuted)
        }
        .font(BrutalFont.label)
        .frame(maxWidth: .infinity, alignment: .center)
    }

    // MARK: - Derived data
    private var isLive: Bool {
        entry.source != nil
    }

    private var uptimeString: String? {
        guard let start = entry.source?.streamStart else { return nil }
        let total = Int(entry.date.timeIntervalSince(start))
        guard total >= 0 else { return nil }
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}
