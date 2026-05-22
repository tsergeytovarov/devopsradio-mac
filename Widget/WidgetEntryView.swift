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
            playButton
            stopButton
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
            HStack(spacing: 10) {
                playButton
                stopButton
            }
            Spacer(minLength: 0)
            brand
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(Color.white)
    }

    // MARK: - Pieces
    private var statusRow: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isLive ? Color.brutalGreen : Color.brutalMuted)
                .frame(width: 8, height: 8)
            Text(isLive ? "LIVE" : "OFF")
                .font(BrutalFont.title)
                .foregroundStyle(isLive ? Color.brutalGreen : Color.brutalMuted)
            Spacer()
            if let n = entry.source?.listeners {
                Text("\(n) listener")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
            } else {
                Text("—")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
            }
            if family == .systemMedium, let uptime = uptimeString {
                Text(uptime)
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
                    .monospacedDigit()
            }
        }
    }

    private var playButton: some View {
        Link(destination: URL(string: "devopsradio://play")!) {
            buttonLabel(symbol: "▶", text: "PLAY")
        }
    }

    private var stopButton: some View {
        Link(destination: URL(string: "devopsradio://stop")!) {
            buttonLabel(symbol: "◼", text: "STOP")
        }
    }

    private func buttonLabel(symbol: String, text: LocalizedStringKey) -> some View {
        HStack(spacing: 6) {
            Spacer(minLength: 0)
            Text("[ \(symbol) ")
                .font(BrutalFont.title)
                .foregroundStyle(Color.brutalGreen)
            Text(text)
                .font(BrutalFont.title)
                .foregroundStyle(Color.brutalGreen)
            Text(" ]")
                .font(BrutalFont.title)
                .foregroundStyle(Color.brutalGreen)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.elevateBlack)
        .brutalBorder(color: Color.brutalGreen)
    }

    private var brand: some View {
        HStack(spacing: 0) {
            Text("> ").foregroundStyle(Color.brutalGreen)
            Text("DevOpsRadio").foregroundStyle(Color.brutalMuted)
        }
        .font(BrutalFont.label)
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
