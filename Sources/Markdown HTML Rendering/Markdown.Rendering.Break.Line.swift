import HTML_Rendering

extension Markdown.Rendering.Break {
    public struct Line: Sendable {
        public var render: @Sendable () -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable () -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Break.Line {
    private static let cached = Markdown.Rendering.capture { WHATWG.HTML.BR.Element() }

    public static var `default`: Self {
        .init { cached }
    }
}

extension Markdown.Rendering {
    @available(*, deprecated, renamed: "Markdown.Rendering.Break.Line")
    public typealias LineBreak = Markdown.Rendering.Break.Line
}
