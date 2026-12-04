extension Markdown.Rendering {
    /// The renderers of the three breaks of Markdown.
    public struct Break: Sendable {
        /// A hard line break: a backslash or two spaces at the end of a line.
        public var line: Line
        /// A soft line break: a plain end of a line inside a paragraph.
        public var soft: Soft
        /// A thematic break: a line of `---`, `***` or `___`.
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
