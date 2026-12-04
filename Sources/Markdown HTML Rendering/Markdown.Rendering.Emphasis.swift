import HTML_Rendering

extension Markdown.Rendering {
    public struct Emphasis: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Emphasis {
    private static let frame = Markdown.Rendering.Frame {
        WHATWG.HTML.Emphasis.Element {
            Markdown.Rendering.Frame.Placeholder()
        }
    }

    public static var `default`: Self {
        .init { input in frame.applying(children: input.children) }
    }
}
