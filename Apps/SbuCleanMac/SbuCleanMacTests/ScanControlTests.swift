import Testing
@testable import SbuClean

struct ScanControlTests {
    @Test func aRunningScanNeverWaits() async {
        await ScanControl().waitWhilePaused()
    }

    @Test func everyWaiterGoesOnWhenThePauseEnds() async {
        let control = ScanControl()
        await control.setPaused(true)
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<4 {
                group.addTask { await control.waitWhilePaused() }
            }
            group.addTask {
                try? await Task.sleep(for: .milliseconds(50))
                await control.setPaused(false)
            }
        }
        #expect(await !control.isPaused)
    }
}
