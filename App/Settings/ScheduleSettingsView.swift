import SwiftUI

struct ScheduleSettingsView: View {
    @EnvironmentObject var controller: ScheduleController

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Schedule")

            ASCIICheckbox(isOn: $controller.schedule.enabled, label: "Enable schedule")

            HStack(spacing: 16) {
                timePicker(label: "Start", hour: $controller.schedule.startHour, minute: $controller.schedule.startMinute)
                timePicker(label: "Stop",  hour: $controller.schedule.stopHour,  minute: $controller.schedule.stopMinute)
            }
            .disabled(!controller.schedule.enabled)
            .opacity(controller.schedule.enabled ? 1.0 : 0.5)

            VStack(alignment: .leading, spacing: 6) {
                sectionHeader("Days")
                HStack(spacing: 4) {
                    ForEach(1...7, id: \.self) { idx in
                        weekdayButton(idx)
                    }
                }
            }
            .disabled(!controller.schedule.enabled)
            .opacity(controller.schedule.enabled ? 1.0 : 0.5)

            divider
            statusLine

            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.voidBlack)
        .foregroundStyle(Color.white)
        .font(BrutalFont.body)
    }

    private func weekdayButton(_ idx: Int) -> some View {
        let isOn = controller.schedule.weekdays.contains(idx)
        return Button {
            if isOn { controller.schedule.weekdays.remove(idx) }
            else    { controller.schedule.weekdays.insert(idx) }
        } label: {
            Text(Calendar.current.veryShortWeekdaySymbols[idx - 1])
                .font(BrutalFont.label)
                .foregroundStyle(isOn ? Color.brutalGreen : Color.brutalMuted)
                .frame(width: 28, height: 26)
                .background(Color.elevateBlack)
                .brutalBorder(color: isOn ? Color.brutalGreen : Color.brutalBorder)
        }
        .buttonStyle(.plain)
    }

    private func timePicker(label: LocalizedStringKey, hour: Binding<Int>, minute: Binding<Int>) -> some View {
        let combined = Binding<Date>(
            get: {
                var c = DateComponents(); c.hour = hour.wrappedValue; c.minute = minute.wrappedValue
                return Calendar.current.date(from: c) ?? Date()
            },
            set: { newDate in
                let c = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                hour.wrappedValue = c.hour ?? 0
                minute.wrappedValue = c.minute ?? 0
            }
        )
        return HStack(spacing: 6) {
            Text(label)
                .font(BrutalFont.label)
                .foregroundStyle(Color.brutalMuted)
            DatePicker("", selection: combined, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .accentColor(Color.brutalGreen)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.brutalBorder)
            .frame(height: 1)
    }

    private func sectionHeader(_ text: LocalizedStringKey) -> some View {
        HStack(spacing: 0) {
            Text("> ").foregroundStyle(Color.brutalGreen)
            Text(text).foregroundStyle(Color.brutalMuted)
        }
        .font(BrutalFont.label)
    }

    @ViewBuilder private var statusLine: some View {
        if let next = controller.nextEvent {
            let format = next.kind == .start
                ? NSLocalizedString("Next start in %@", comment: "")
                : NSLocalizedString("Next stop in %@", comment: "")
            Text(String(format: format, formatted(next.date.timeIntervalSinceNow)))
                .font(BrutalFont.label)
                .foregroundStyle(Color.brutalMuted)
        } else {
            Text(controller.schedule.enabled ? "—" : "Schedule disabled")
                .font(BrutalFont.label)
                .foregroundStyle(Color.brutalMuted)
        }
    }

    private func formatted(_ seconds: TimeInterval) -> String {
        let total = max(Int(seconds), 0)
        let h = total / 3600
        let m = (total % 3600) / 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }
}
