extension Markdown.Rendering {
    public struct Break: Sendable {
        public var line: Line
        public var soft: Soft
        public var thematic: Thematic

        public init(
            line: Line = .default,
            soft: Soft = .default,
            thematic: Thematic = .default
        ) {
            self.line = line
            self.soft = soft
            self.thematic = thematic
        }
    }
}

extension Markdown.Rendering.Break {
    public static var `default`: Self { .init() }
}
