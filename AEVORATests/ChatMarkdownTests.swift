import Foundation
import Testing
@testable import AEVORA

struct ChatMarkdownTests {
    private func plain(_ text: String) -> String {
        String(ChatMarkdown.attributed(text).characters)
    }

    @Test func boldMarkersAreHiddenAndTheTextIsBold() throws {
        let attributed = ChatMarkdown.attributed("Visit **Vegueta** today")
        #expect(String(attributed.characters) == "Visit Vegueta today")
        let run = try #require(attributed.runs.first { $0.inlinePresentationIntent?.contains(.stronglyEmphasized) == true })
        #expect(String(attributed[run.range].characters) == "Vegueta")
    }

    @Test func listMarkersBecomeBullets() {
        #expect(plain("*   **Caja**: fish\n- Park\n+ Beach") == "• Caja: fish\n• Park\n• Beach")
    }

    @Test func headingsBecomeBoldLines() {
        #expect(plain("## Where to eat\nTapas") == "Where to eat\nTapas")
    }

    @Test func separatorLinesAreRemoved() {
        #expect(plain("One\n---\nTwo") == "One\n\nTwo")
    }

    @Test func plainTextAndEmptyLinesAreKept() {
        #expect(plain("First line.\n\nSecond line.") == "First line.\n\nSecond line.")
    }

    @Test func numberedListsAreKept() {
        #expect(plain("1. Cathedral\n2. Museum") == "1. Cathedral\n2. Museum")
    }
}
