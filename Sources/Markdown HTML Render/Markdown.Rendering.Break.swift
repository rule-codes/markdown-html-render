extension Markdown.Rendering {
    public struct Break: Sendable {
        public var line: Line
        public var thematic: Thematic

        public init(
            line: Line = .default,
            thematic: Thematic = .default
        ) {
            self.line = line
            self.thematic = thematic
        }
    }
}

extension Markdown.Rendering.Break {
    public static var `default`: Self { .init() }
}
