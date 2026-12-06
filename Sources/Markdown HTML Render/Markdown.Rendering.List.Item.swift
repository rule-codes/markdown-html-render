import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import HTML_Render
import Layout

extension Markdown.Rendering.List {
    public struct Item: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.List.Item {
    private static let frame = Markdown.Rendering.Frame {
        WHATWG.HTML.ListItem.Element {
            CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.vertical(spacing: .rem(0.5)) {
                Markdown.Rendering.Frame.Placeholder()
            }
        }
    }

    public static var `default`: Self {
        .init { input in frame.applying(children: input.children) }
    }
}

extension Markdown.Rendering {
    @available(*, deprecated, renamed: "Markdown.Rendering.List.Item")
    public typealias ListItem = Markdown.Rendering.List.Item
}
