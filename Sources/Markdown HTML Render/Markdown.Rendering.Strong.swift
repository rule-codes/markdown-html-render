import HTML_Rendering

extension Markdown.Rendering {
    public struct Strong: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Strong {
    private static let frame = Markdown.Rendering.Frame {
        WHATWG.HTML.StrongImportance.Element {
            Markdown.Rendering.Frame.Placeholder()
        }
    }

    public static var `default`: Self {
        .init { input in frame.applying(children: input.children) }
    }
}
