import Foundation

struct Schedule: Codable, Equatable {
    var enabled: Bool
    var startHour: Int
    var startMinute: Int
    var stopHour: Int
    var stopMinute: Int
    /// Calendar.weekday values: 1=Sunday … 7=Saturday.
    var weekdays: Set<Int>

    static let `default` = Schedule(
        enabled: false,
        startHour: 9, startMinute: 0,
        stopHour: 18, stopMinute: 0,
        weekdays: [2, 3, 4, 5, 6]
    )

    enum EventKind { case start, stop }
    struct Event: Equatable { let kind: EventKind; let date: Date }

    func isInsideWindow(at date: Date, calendar: Calendar = .current) -> Bool {
        guard enabled else { return false }
        let weekday = calendar.component(.weekday, from: date)
        guard weekdays.contains(weekday) else { return false }
        let comps = calendar.dateComponents([.hour, .minute], from: date)
        let h = comps.hour ?? 0, m = comps.minute ?? 0
        let now = h * 60 + m
        let start = startHour * 60 + startMinute
        let stop = stopHour * 60 + stopMinute
        return now >= start && now < stop
    }

    /// The next scheduled event (start or stop) strictly after `date`.
    /// Returns nil when `enabled == false`.
    func nextEvent(after date: Date, calendar: Calendar = .current) -> Event? {
        guard enabled else { return nil }
        var current = date
        // Scan up to 14 days forward.
        for _ in 0..<14 {
            guard let start = time(on: current, hour: startHour, minute: startMinute, calendar: calendar),
                  let stop = time(on: current, hour: stopHour, minute: stopMinute, calendar: calendar) else {
                return nil
            }
            let weekday = calendar.component(.weekday, from: current)
            if weekdays.contains(weekday) {
                if date < start { return Event(kind: .start, date: start) }
                if date < stop  { return Event(kind: .stop, date: stop) }
            }
            // Move to the next day at 00:00 and try again.
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: current)) else {
                return nil
            }
            current = nextDay
        }
        return nil
    }

    private func time(on date: Date, hour: Int, minute: Int, calendar: Calendar) -> Date? {
        var comps = calendar.dateComponents([.year, .month, .day], from: date)
        comps.hour = hour
        comps.minute = minute
        comps.second = 0
        return calendar.date(from: comps)
    }
}
