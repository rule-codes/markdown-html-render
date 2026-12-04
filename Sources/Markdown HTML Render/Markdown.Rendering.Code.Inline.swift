import HTML_Rendering

extension Markdown.Rendering.Code {
    public struct Inline: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Code.Inline {

    private static let frame = Markdown.Rendering.Frame {
        WHATWG.HTML.Code.Element {
            Markdown.Rendering.Frame.Placeholder()
        }
    }

    public static var `default`: Self {
        .init { input in frame.applying(children: [.text(input.code)]) }
    }
}

extension Markdown.Rendering {
    @available(*, deprecated, renamed: "Markdown.Rendering.Code.Inline")
    public typealias InlineCode = Markdown.Rendering.Code.Inline
}
