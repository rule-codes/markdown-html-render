import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Configuration {

    public struct Style: Sendable {
        public var diagnostic: DiagnosticStyle
        public var blockQuote: BlockQuoteStyle
        public var icons: Icons

        public init(
            diagnostic: DiagnosticStyle = .default,
            blockQuote: BlockQuoteStyle = .default,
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
