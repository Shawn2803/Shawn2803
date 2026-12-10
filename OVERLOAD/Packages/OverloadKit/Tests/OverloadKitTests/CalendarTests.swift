import XCTest
@testable import OverloadKit

final class CalendarTests: XCTestCase {
    let calendar = Fixtures.calendar
    /// Lunes a sábado (2…7); domingo (1) descanso.
    let weekdays: Set<Int> = [2, 3, 4, 5, 6, 7]

    private func days(_ offsets: [Int]) -> Set<Date> {
        ConsistencyCalendar.days(from: offsets.map { Fixtures.day($0) }, calendar: calendar)
    }

    func testStatuses() {
        let completed = days([0, 1])
        let partial = days([2])
        let today = Fixtures.day(8)
        func status(_ offset: Int) -> DayStatus {
            ConsistencyCalendar.status(for: Fixtures.day(offset), completed: completed, partial: partial,
                                       trainingWeekdays: weekdays, trackingStart: Fixtures.day(0),
                                       today: today, calendar: calendar)
        }
        XCTAssertEqual(status(0), .completed)
        XCTAssertEqual(status(2), .partial)
        XCTAssertEqual(status(3), .missed)
        XCTAssertEqual(status(6), .rest)        // domingo
        XCTAssertEqual(status(8), .future)      // hoy, aún sin entrenar
        XCTAssertEqual(status(9), .future)
        XCTAssertEqual(status(-1), .untracked)
    }

    func testScheduledRestDoesNotBreakStreak() {
        // Lun–sáb entrenados, domingo descanso, lunes entrenado.
        let completed = days([0, 1, 2, 3, 4, 5, 7])
        let streak = ConsistencyCalendar.currentStreak(completed: completed, partial: [], trainingWeekdays: weekdays,
                                                       trackingStart: Fixtures.day(0), today: Fixtures.day(7), calendar: calendar)
        XCTAssertEqual(streak, 7)
    }

    func testMissedDayBreaksStreak() {
        let completed = days([0, 1, 3, 4])
        let streak = ConsistencyCalendar.currentStreak(completed: completed, partial: [], trainingWeekdays: weekdays,
                                                       trackingStart: Fixtures.day(0), today: Fixtures.day(4), calendar: calendar)
        XCTAssertEqual(streak, 2)
    }

    func testTodayPendingDoesNotBreakStreak() {
        let completed = days([0, 1, 2])
        let streak = ConsistencyCalendar.currentStreak(completed: completed, partial: [], trainingWeekdays: weekdays,
                                                       trackingStart: Fixtures.day(0), today: Fixtures.day(3), calendar: calendar)
        XCTAssertEqual(streak, 3)
    }

    func testStreakWithoutPlanToleratesShortGaps() {
        let completed = days([0, 2, 5])
        let streak = ConsistencyCalendar.currentStreak(completed: completed, partial: [], trainingWeekdays: nil,
                                                       trackingStart: nil, today: Fixtures.day(6), calendar: calendar)
        XCTAssertEqual(streak, 3)
        let broken = ConsistencyCalendar.currentStreak(completed: days([0, 10]), partial: [], trainingWeekdays: nil,
                                                       trackingStart: nil, today: Fixtures.day(10), calendar: calendar)
        XCTAssertEqual(broken, 1)
    }

    func testGridIsChronologicalAndSized() {
        let grid = ConsistencyCalendar.grid(days: 30, completed: days([0]), partial: [], trainingWeekdays: weekdays,
                                            trackingStart: Fixtures.day(0), today: Fixtures.day(3), calendar: calendar)
        XCTAssertEqual(grid.count, 30)
        XCTAssertEqual(grid.last?.date, calendar.startOfDay(for: Fixtures.day(3)))
        XCTAssertEqual(grid[grid.count - 4].status, .completed)
        XCTAssertEqual(grid.first?.status, .untracked)
    }

    func testAdherenceIgnoresRestDays() {
        let grid = [
            CalendarDay(date: Fixtures.day(0), status: .completed),
            CalendarDay(date: Fixtures.day(1), status: .rest),
            CalendarDay(date: Fixtures.day(2), status: .missed),
            CalendarDay(date: Fixtures.day(3), status: .partial),
            CalendarDay(date: Fixtures.day(4), status: .future)
        ]
        XCTAssertEqual(ConsistencyCalendar.adherence(grid), 0.5, accuracy: 0.0001)
    }
}
