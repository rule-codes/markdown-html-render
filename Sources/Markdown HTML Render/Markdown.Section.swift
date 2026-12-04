extension Markdown {
    public struct Section {
        public let title: String
        public let id: String
        public let level: Int
        public let timestamp: Markdown.Timestamp?

        public init(
            title: String,
            id: String,
            level: some BinaryInteger,
            timestamp: Markdown.Timestamp?
        ) {
            self.title = title
            self.id = id
            self.level = Int(level)
            self.timestamp = timestamp
        }
    }
}

extension Markdown.Section {
    public var anchor: String {
        "#\(id)"
    }
}
