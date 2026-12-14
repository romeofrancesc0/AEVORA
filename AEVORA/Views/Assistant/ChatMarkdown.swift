import Foundation

/// Turns the Markdown that models like to write into text a chat bubble can show:
/// bold and italic work, list markers become bullets and headings become bold lines.
/// Tables and other block elements are not supported by `Text`, so they stay as text.
enum ChatMarkdown {
    static func attributed(_ text: String) -> AttributedString {
        let prepared = text
            .components(separatedBy: "\n")
            .map(prepareLine)
            .joined(separator: "\n")
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace,
            failurePolicy: .returnPartiallyParsedIfPossible
        )
        return (try? AttributedString(markdown: prepared, options: options)) ?? AttributedString(text)
    }

    /// Rewrites the block syntax of one line into plain text plus inline Markdown.
    static func prepareLine(_ line: String) -> String {
        let trimmed = line.drop { $0 == " " }
        let indent = String(repeating: " ", count: line.count - trimmed.count)

        for marker in ["* ", "- ", "+ "] where trimmed.hasPrefix(marker) {
            let item = trimmed.dropFirst(marker.count).drop { $0 == " " }
            return indent + "• " + item
        }
        if trimmed.hasPrefix("#") {
            let title = trimmed.drop { $0 == "#" }.trimmingCharacters(in: .whitespaces)
            return title.isEmpty ? "" : "**\(title)**"
        }
        if ["---", "***", "___"].contains(String(trimmed).trimmingCharacters(in: .whitespaces)) {
            return ""
        }
        return line
    }
}
