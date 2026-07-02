import Foundation

/// Rule-based filler-word stripping, per spec Step 4 — no LLM call.
enum Cleanup {
    private static let fillerPattern: NSRegularExpression = {
        let fillers = ["um", "uh", "uhh", "umm", "erm", "ah", "hmm", "like", "you know"]
        let alternation = fillers.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
        let pattern = #"(?i)\b(\#(alternation))\b[,]?\s*"#
        return try! NSRegularExpression(pattern: pattern)
    }()

    static func strip(_ text: String) -> String {
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let withoutFillers = fillerPattern.stringByReplacingMatches(in: text, range: range, withTemplate: "")

        let collapsedSpaces = withoutFillers.replacingOccurrences(
            of: #"[ \t]{2,}"#, with: " ", options: .regularExpression
        )
        let collapsedPunctuation = collapsedSpaces.replacingOccurrences(
            of: #"\s+([,.!?])"#, with: "$1", options: .regularExpression
        )

        return collapsedPunctuation.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
