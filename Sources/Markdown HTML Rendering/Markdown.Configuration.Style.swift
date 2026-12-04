import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Configuration {

    public struct Style: Sendable {
        public var diagnostic: Diagnostic
        public var blockQuote: Quote
        public var icons: Icons

        public init(
            diagnostic: Diagnostic = .default,
            blockQuote: Quote = .default,
            icons: Icons = .default
        ) {
            self.diagnostic = diagnostic
            self.blockQuote = blockQuote
            self.icons = icons
        }
    }
}

extension Markdown.Configuration.Style {
    public static var `default`: Self { .init() }
}
