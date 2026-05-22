import SwiftUI

struct ScheduleSettingsView: View {
    @EnvironmentObject var controller: ScheduleController

    private static let weekdayShortNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        Form {
            Toggle("Enable schedule", isOn: $controller.schedule.enabled)

            HStack(spacing: 16) {
                timePicker(label: "Start", hour: $controller.schedule.startHour, minute: $controller.schedule.startMinute)
                timePicker(label: "Stop",  hour: $controller.schedule.stopHour,  minute: $controller.schedule.stopMinute)
            }
            .disabled(!controller.schedule.enabled)

            VStack(alignment: .leading, spacing: 4) {
                Text("Days").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    ForEach(1...7, id: \.self) { idx in
                        Toggle(isOn: Binding(
                            get: { controller.schedule.weekdays.contains(idx) },
                            set: { isOn in
                                if isOn { controller.schedule.weekdays.insert(idx) }
                                else    { controller.schedule.weekdays.remove(idx) }
                            }
                        )) {
                            Text(Self.weekdayShortNames[idx - 1])
                                .font(.caption2)
                        }
                        .toggleStyle(.button)
                    }
                }
            }
            .disabled(!controller.schedule.enabled)

            Divider()
            statusLine
        }
        .padding(20)
        .frame(width: 460)
    }

    private func timePicker(label: String, hour: Binding<Int>, minute: Binding<Int>) -> some View {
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
            Text(label).foregroundStyle(.secondary)
            DatePicker("", selection: combined, displayedComponents: .hourAndMinute)
                .labelsHidden()
        }
    }

    @ViewBuilder private var statusLine: some View {
        if let next = controller.nextEvent {
            let delta = next.date.timeIntervalSinceNow
            let label = next.kind == .start ? "Next start" : "Next stop"
            Text("\(label) in \(formatted(delta))")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else {
            Text(controller.schedule.enabled ? "—" : "Schedule disabled")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func formatted(_ seconds: TimeInterval) -> String {
        let total = max(Int(seconds), 0)
        let h = total / 3600
        let m = (total % 3600) / 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }
}
