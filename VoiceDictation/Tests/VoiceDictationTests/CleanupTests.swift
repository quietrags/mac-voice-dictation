import Testing
@testable import VoiceDictation

struct CleanupTests {
    @Test func stripsBasicFillers() {
        #expect(Cleanup.strip("um so I think, uh, we should go") == "so I think, we should go")
    }

    @Test func stripsLikeAndYouKnow() {
        #expect(Cleanup.strip("it was, like, you know, pretty good") == "it was, pretty good")
    }

    @Test func leavesCleanTextUnchanged() {
        #expect(Cleanup.strip("This sentence has no filler words.") == "This sentence has no filler words.")
    }

    @Test func collapsesExtraSpacesAfterStripping() {
        #expect(Cleanup.strip("um   uh   let's begin") == "let's begin")
    }
}
