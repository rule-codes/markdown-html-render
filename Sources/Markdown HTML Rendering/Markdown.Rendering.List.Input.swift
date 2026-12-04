import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Rendering.List {
    public struct Input: Sendable {
        public let isOrdered: Bool
        public let children: [Markdown.Rendering.Action]

        public init(isOrdered: Bool, children: [Markdown.Rendering.Action]) {
            self.isOrdered = isOrdered
            self.children = children
        }
    }
}
