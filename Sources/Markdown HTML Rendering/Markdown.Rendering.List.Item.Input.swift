import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import HTML_Rendering
import Layout

extension Markdown.Rendering.List.Item {
    public struct Input: Sendable {
        public let children: [Markdown.Rendering.Action]

        public init(children: [Markdown.Rendering.Action]) {
            self.children = children
        }
    }
}
