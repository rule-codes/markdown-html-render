import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core

extension Markdown.Rendering.Heading {
    public struct Input: Sendable {
        public let level: Int
        public let slug: String
        public let plainText: String
        public let children: [Markdown.Rendering.Action]

        public init(
            level: Int,
            slug: String,
            plainText: String,
            children: [Markdown.Rendering.Action]
        ) {
            self.level = level
            self.slug = slug
            self.plainText = plainText
            self.children = children
        }
    }
}
