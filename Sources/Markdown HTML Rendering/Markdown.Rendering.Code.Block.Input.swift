import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Rendering.Code.Block {
    public struct Input: Sendable {
        // swift-linter:disable:next raw concept
        // REASON: a code block's programming-language name from the info string, such as swift; IETF.RFC.`5646`.Tag is a human language and refuses or misreads it, and no owner names programming languages.
        public let language: String?
        public let code: String
        public let highlightLines: String?

        // swift-linter:disable:next raw concept
        // REASON: a code block's programming-language name from the info string, such as swift; IETF.RFC.`5646`.Tag is a human language and refuses or misreads it, and no owner names programming languages.
        public init(language: String?, code: String, highlightLines: String?) {
            self.language = language
            self.code = code
            self.highlightLines = highlightLines
        }
    }
}
