/// Makes one sample at a time on the render thread, without locks or allocations.
nonisolated protocol SampleSource: Sendable {
    /// The next sample, within [-1, 1].
    mutating func next() -> Float
}
