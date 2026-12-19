import Testing
@testable import SbuBinder

struct FrameVoterTests {
    @Test func savesWhenThreeFramesAgree() {
        var voter = FrameVoter()
        #expect(voter.add(.card("1")) == nil)
        #expect(voter.add(.card("1")) == nil)
        #expect(voter.add(.card("1")) == "1")
        #expect(voter.add(.card("1")) == nil)
    }

    @Test func aDisagreeingFrameStartsOver() {
        var voter = FrameVoter()
        _ = voter.add(.card("1"))
        _ = voter.add(.card("1"))
        #expect(voter.add(.card("2")) == nil)
        #expect(voter.add(.card("1")) == nil)
        #expect(voter.add(.unknown) == nil)
        #expect(voter.add(.card("1")) == nil)
    }

    @Test func theSameCardAgainOnlyAfterItLeftTheFrame() {
        var voter = FrameVoter(framesNeeded: 2)
        _ = voter.add(.card("1"))
        #expect(voter.add(.card("1")) == "1")
        _ = voter.add(.unknown)
        _ = voter.add(.card("1"))
        #expect(voter.add(.card("1")) == nil)
        _ = voter.add(.noCard)
        _ = voter.add(.card("1"))
        #expect(voter.add(.card("1")) == "1")
    }

    @Test func aDifferentCardNeedsNoGap() {
        var voter = FrameVoter(framesNeeded: 2)
        _ = voter.add(.card("1"))
        _ = voter.add(.card("1"))
        _ = voter.add(.card("2"))
        #expect(voter.add(.card("2")) == "2")
    }
}
