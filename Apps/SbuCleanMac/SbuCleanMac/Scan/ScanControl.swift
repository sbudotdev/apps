/// Lets the user hold a running scan and let it go again.
actor ScanControl {
    private(set) var isPaused = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func setPaused(_ isPaused: Bool) {
        self.isPaused = isPaused
        guard !isPaused else { return }

        for waiter in waiters {
            waiter.resume()
        }
        waiters = []
    }

    /// Returns at once when the scan runs, or when it runs again.
    func waitWhilePaused() async {
        guard isPaused else { return }

        await withCheckedContinuation { waiters.append($0) }
    }
}
