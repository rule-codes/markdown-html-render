import HTML_Render

extension Markdown.Rendering.Code.Inline {
    public struct Input: Sendable {
        public let code: String

        public init(code: String) {
            self.code = code
        }
    }
}
