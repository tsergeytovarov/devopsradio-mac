import SwiftUI

struct ControlsView: View {
    @EnvironmentObject var engine: RadioEngine
    @EnvironmentObject var status: StatusService
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            statusRow
            divider
            playButton
            divider
            volumeBlock(title: "Volume", value: $engine.mainVolume)
            divider
            asmrBlock
            divider
            footer
        }
        .padding(14)
        .background(Color.voidBlack)
        .foregroundStyle(Color.white)
        .font(BrutalFont.body)
    }

    // MARK: - Status row
    private var statusRow: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(stateColor)
                .frame(width: 8, height: 8)
            Text(stateLabel)
                .font(BrutalFont.title)
                .foregroundStyle(stateColor)
            Spacer()
            if let n = status.listeners {
                Text("\(n) listener")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
            }
        }
    }

    private var stateColor: Color {
        if engine.isBuffering { return .brutalYellow }
        return engine.isPlaying ? .brutalGreen : .brutalMuted
    }

    private var stateLabel: LocalizedStringKey {
        if engine.isBuffering { return "RECONNECTING…" }
        return engine.isPlaying ? "LIVE" : "OFF"
    }

    // MARK: - Play button
    private var playButton: some View {
        Button(action: { engine.toggle() }) {
            HStack {
                Spacer()
                Text(engine.isPlaying ? "[ ◼ \(NSLocalizedString("Stop", comment: "")) ]" : "[ ▶ \(NSLocalizedString("Play", comment: "")) ]")
                    .font(BrutalFont.title)
                    .foregroundStyle(Color.brutalGreen)
                    .padding(.vertical, 8)
                Spacer()
            }
            .background(Color.elevateBlack)
            .brutalBorder(color: Color.brutalGreen)
        }
        .buttonStyle(.plain)
        .keyboardShortcut(.space, modifiers: [])
    }

    // MARK: - Volume block
    private func volumeBlock(title: LocalizedStringKey, value: Binding<Float>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("> ").foregroundStyle(Color.brutalGreen) + Text(title).foregroundStyle(Color.brutalMuted)
                Spacer()
                Text("\(Int(value.wrappedValue * 100))%")
                    .foregroundStyle(Color.brutalGreen)
            }
            .font(BrutalFont.label)
            ASCIIVolumeBar(value: value)
        }
    }

    // MARK: - ASMR block
    private var asmrBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("> ").foregroundStyle(Color.brutalGreen) + Text("Ambient layers").foregroundStyle(Color.brutalMuted)
                Spacer()
                if !engine.isPlaying {
                    Text("requires Play")
                        .foregroundStyle(Color.brutalMuted)
                }
            }
            .font(BrutalFont.label)

            ASCIICheckbox(isOn: $engine.keyboardOn, label: "Keyboard ASMR", enabled: engine.isPlaying)
            ASCIICheckbox(isOn: $engine.cafeOn, label: "Cafe Ambience", enabled: engine.isPlaying)

            // ASMR volume sub-block
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("> ").foregroundStyle(Color.brutalGreen) + Text("ASMR volume").foregroundStyle(Color.brutalMuted)
                    Spacer()
                    Text("\(Int(engine.asmrVolume * 100))%")
                        .foregroundStyle(engine.isPlaying ? Color.brutalGreen : Color.brutalMuted)
                }
                .font(BrutalFont.label)
                ASCIIVolumeBar(value: $engine.asmrVolume)
                    .opacity(engine.isPlaying ? 1.0 : 0.5)
                    .disabled(!engine.isPlaying)
            }
        }
    }

    // MARK: - Footer
    private var footer: some View {
        HStack {
            footerButton("[ \(NSLocalizedString("Settings…", comment: "")) ]") { openSettings() }
            Spacer()
            footerButton("[ \(NSLocalizedString("Quit", comment: "")) ]") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q", modifiers: .command)
        }
    }

    private func footerButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(BrutalFont.label)
                .foregroundStyle(Color.brutalMuted)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Divider
    private var divider: some View {
        Rectangle()
            .fill(Color.brutalBorder)
            .frame(height: 1)
    }
}
