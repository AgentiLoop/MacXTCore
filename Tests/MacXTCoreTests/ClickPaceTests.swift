import Testing
@testable import MacXTCore

@Test(arguments: [0.1, 0.3, 0.8])
func mouseClickIntervalsKeepHostTimeWhileGuestIsBusy(interval: Double) {
    var pace = GuestPace()
    var now = 100.0, guest = 0.0
    pace.restart(at: now)
    pace.called()
    pace.clicked(at: now)
    while now < 100 + interval {
        let start = now
        now += 0.001 / 6
        guest += 0.001
        pace.passed(0.001, rest: 0, from: start, to: now, .free)
        if pace.sleeps(at: now) { now = max(now, pace.due) }
    }
    #expect(abs(guest - interval) < 0.01)
}

@Test func clickPacingAlsoAppliesDuringDiskActivityAndExpires() {
    var pace = GuestPace()
    pace.restart(at: 100)
    pace.clicked(at: 100)
    pace.passed(0.02, rest: 0, from: 100, to: 100.001, .disk)
    #expect(pace.sleeps(at: 100.001))
    pace.passed(0.02, rest: 0, from: 101.1, to: 101.101, .disk)
    #expect(!pace.sleeps(at: 101.101))
    pace.clicked(at: 101.101)
    pace.passed(0.02, rest: 0, from: 101.101, to: 101.102, .free)
    #expect(pace.sleeps(at: 101.102))
}

@Test func clickPacingDoesNotThrottleOrdinaryBusyWorkOrSurviveReset() {
    var pace = GuestPace()
    pace.restart(at: 100)
    pace.clicked(at: 100)
    pace.restart(at: 100)
    pace.passed(0.1, rest: 0, from: 100, to: 100.01, .free)
    #expect(!pace.sleeps(at: 100.01))
}
