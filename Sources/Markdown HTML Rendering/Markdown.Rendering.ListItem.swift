import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import HTML_Rendering
import Layout

extension Markdown.Rendering {
    public struct ListItem: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.ListItem {
    public struct Input: Sendable {
        public let children: [Markdown.Rendering.Action]

        public init(children: [Markdown.Rendering.Action]) {
            self.children = children
        }
    }
}

extension Markdown.Rendering.ListItem {
    private static let frame = Markdown.Rendering.Frame {
        WHATWG.HTML.ListItem.Element {
            CSS.HTML.Layout.Render.vertical(spacing: .rem(0.5)) {
                Markdown.Rendering.Frame.Placeholder()
            }
        }
    }

    public static var `default`: Self {
        .init { input in frame.applying(children: input.children) }
    }
}
