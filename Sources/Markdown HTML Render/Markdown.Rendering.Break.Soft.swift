extension Markdown.Rendering.Break {
    public struct Soft: Sendable {
        public var render: @Sendable () -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable () -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Break.Soft {
    public static var `default`: Self {
        .init {
            [.text(" ")]
        }
    }
}
