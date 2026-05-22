import XCTest
@testable import DevOpsRadio

final class ScheduleTests: XCTestCase {
    private let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Moscow")!
        return c
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        var comps = DateComponents()
        comps.year = y; comps.month = m; comps.day = d; comps.hour = h; comps.minute = min
        comps.timeZone = TimeZone(identifier: "Europe/Moscow")
        return cal.date(from: comps)!
    }

    func test_isInsideWindow_inside_returns_true() {
        let s = Schedule(enabled: true,
                         startHour: 9, startMinute: 0,
                         stopHour: 18, stopMinute: 0,
                         weekdays: [2, 3, 4, 5, 6])
        let mondayNoon = date(2026, 5, 25, 12, 0) // Monday
        XCTAssertTrue(s.isInsideWindow(at: mondayNoon, calendar: cal))
    }

    func test_isInsideWindow_outside_hours_returns_false() {
        let s = Schedule(enabled: true,
                         startHour: 9, startMinute: 0,
                         stopHour: 18, stopMinute: 0,
                         weekdays: [2, 3, 4, 5, 6])
        let mondayMorning = date(2026, 5, 25, 8, 30)
        XCTAssertFalse(s.isInsideWindow(at: mondayMorning, calendar: cal))
    }

    func test_isInsideWindow_wrong_weekday_returns_false() {
        let s = Schedule(enabled: true,
                         startHour: 9, startMinute: 0,
                         stopHour: 18, stopMinute: 0,
                         weekdays: [2, 3, 4, 5, 6])
        let saturday = date(2026, 5, 23, 12, 0)
        XCTAssertFalse(s.isInsideWindow(at: saturday, calendar: cal))
    }

    func test_nextEvent_returns_start_if_before_window() {
        let s = Schedule(enabled: true,
                         startHour: 9, startMinute: 0,
                         stopHour: 18, stopMinute: 0,
                         weekdays: [2, 3, 4, 5, 6])
        let mondayBefore = date(2026, 5, 25, 7, 0)
        let evt = s.nextEvent(after: mondayBefore, calendar: cal)
        XCTAssertNotNil(evt)
        XCTAssertEqual(evt?.kind, .start)
        XCTAssertEqual(cal.component(.hour, from: evt!.date), 9)
        XCTAssertEqual(cal.component(.day, from: evt!.date), 25)
    }

    func test_nextEvent_returns_stop_if_inside_window() {
        let s = Schedule(enabled: true,
                         startHour: 9, startMinute: 0,
                         stopHour: 18, stopMinute: 0,
                         weekdays: [2, 3, 4, 5, 6])
        let mondayNoon = date(2026, 5, 25, 12, 0)
        let evt = s.nextEvent(after: mondayNoon, calendar: cal)
        XCTAssertEqual(evt?.kind, .stop)
        XCTAssertEqual(cal.component(.hour, from: evt!.date), 18)
    }

    func test_nextEvent_skips_to_next_valid_weekday() {
        let s = Schedule(enabled: true,
                         startHour: 9, startMinute: 0,
                         stopHour: 18, stopMinute: 0,
                         weekdays: [2, 3, 4, 5, 6])
        let fridayEvening = date(2026, 5, 22, 19, 0) // Friday after stop
        let evt = s.nextEvent(after: fridayEvening, calendar: cal)
        XCTAssertEqual(evt?.kind, .start)
        // Next is Monday May 25
        XCTAssertEqual(cal.component(.day, from: evt!.date), 25)
    }

    func test_nextEvent_disabled_returns_nil() {
        let s = Schedule(enabled: false, startHour: 9, startMinute: 0, stopHour: 18, stopMinute: 0, weekdays: [2, 3, 4, 5, 6])
        XCTAssertNil(s.nextEvent(after: date(2026, 5, 25, 12, 0), calendar: cal))
    }
}
