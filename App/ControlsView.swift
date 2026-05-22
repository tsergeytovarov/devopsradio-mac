import SwiftUI

struct ControlsView: View {
    @EnvironmentObject var engine: RadioEngine
    @EnvironmentObject var status: StatusService
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            statusRow
            Divider()
            playButton
            Divider()
            volumeBlock
            Divider()
            asmrBlock
            Divider()
            footer
        }
        .padding(14)
    }

    // MARK: - Status row
    private var statusRow: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(stateColor)
                .frame(width: 10, height: 10)
            Text(stateLabel)
                .font(.caption.bold())
            Spacer()
            if let n = status.listeners {
                Text("\(n) listener\(n == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var stateColor: Color {
        if engine.isBuffering { return .orange }
        return engine.isPlaying ? .green : .gray
    }

    private var stateLabel: String {
        if engine.isBuffering { return "RECONNECTING…" }
        return engine.isPlaying ? "LIVE" : "OFF"
    }

    // MARK: - Play
    private var playButton: some View {
        Button(action: { engine.toggle() }) {
            HStack {
                Image(systemName: engine.isPlaying ? "stop.fill" : "play.fill")
                Text(engine.isPlaying ? "Stop" : "Play")
                    .font(.headline)
                Spacer()
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.accentColor.opacity(0.18)))
        }
        .buttonStyle(.plain)
        .keyboardShortcut(.space, modifiers: [])
    }

    // MARK: - Main volume
    private var volumeBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Volume").font(.caption).foregroundStyle(.secondary)
            Slider(value: $engine.mainVolume, in: 0...1)
        }
    }

    // MARK: - ASMR
    private var asmrBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Ambient layers").font(.caption).foregroundStyle(.secondary)
                Spacer()
                if !engine.isPlaying {
                    Text("requires Play")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            Toggle(isOn: $engine.keyboardOn) {
                Label("Keyboard ASMR", systemImage: "keyboard")
            }
            Toggle(isOn: $engine.cafeOn) {
                Label("Cafe Ambience", systemImage: "cup.and.saucer")
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("ASMR volume").font(.caption).foregroundStyle(.secondary)
                Slider(value: $engine.asmrVolume, in: 0...1)
            }
        }
        .disabled(!engine.isPlaying)
        .opacity(engine.isPlaying ? 1.0 : 0.5)
    }

    // MARK: - Footer
    private var footer: some View {
        HStack {
            Button("Settings…") { openSettings() }
            Spacer()
            Button("Quit") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q", modifiers: .command)
        }
    }
}
