import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core
import Layout

extension Markdown.Rendering.Quote {
    public struct Input: Sendable {
        public let kind: String
        public let children: [Markdown.Rendering.Action]
        public let isDiagnostic: Bool
        public let diagnosticLevel: Markdown.Diagnostic.Level?
        /// The configured colours for block quotes, looked up by `kind`.
        public let style: Markdown.Configuration.Style.Quote

        public init(
            kind: String,
            children: [Markdown.Rendering.Action],
            isDiagnostic: Bool,
            diagnosticLevel: Markdown.Diagnostic.Level?,
            style: Markdown.Configuration.Style.Quote = .default
        ) {
            self.kind = kind
            self.children = children
            self.isDiagnostic = isDiagnostic
            self.diagnosticLevel = diagnosticLevel
            self.style = style
        }
    }
}
