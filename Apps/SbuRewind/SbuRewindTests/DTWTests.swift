import Testing
@testable import SbuRewind

struct DTWTests {
    @Test func aSequenceIsAtZeroFromItself() {
        let sequence: [[Float]] = [[0, 1], [2, 3], [4, 5]]
        #expect(DTW.distance(sequence, sequence) == 0)
    }

    @Test func aStretchedSequenceStaysAtZero() {
        let sequence: [[Float]] = [[0], [1], [2], [3]]
        let stretched: [[Float]] = [[0], [0], [1], [1], [2], [2], [3], [3]]
        #expect(DTW.distance(sequence, stretched) == 0)
    }

    @Test func anEmptySequenceHasNoDistance() {
        #expect(DTW.distance([], [[1]]) == nil)
    }
}
