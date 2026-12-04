import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core
import Layout

extension Markdown.Rendering {
    public struct BlockQuote: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.BlockQuote {
    public struct Input: Sendable {
        public let kind: String
        public let children: [Markdown.Rendering.Action]
        public let isDiagnostic: Bool
        public let diagnosticLevel: Markdown.Diagnostic.Level?
        /// The configured colours for block quotes, looked up by `kind`.
        public let style: Markdown.Configuration.Style.BlockQuoteStyle

        public init(
            kind: String,
            children: [Markdown.Rendering.Action],
            isDiagnostic: Bool,
            diagnosticLevel: Markdown.Diagnostic.Level?,
            style: Markdown.Configuration.Style.BlockQuoteStyle = .default
        ) {
            self.kind = kind
            self.children = children
            self.isDiagnostic = isDiagnostic
            self.diagnosticLevel = diagnosticLevel
            self.style = style
        }
    }
}

extension Markdown.Rendering.BlockQuote {
    public static var `default`: Self {
        .init { input in
            guard let level = input.diagnosticLevel else {
                let style = input.style.style(input.kind)
                return Markdown.Rendering.capture {
                    WHATWG.HTML.BlockQuote.Element {
                        CSS.HTML.Layout.Render.vertical(spacing: .rem(0.5)) {
                            WHATWG.HTML.StrongImportance.Element {
                                WHATWG.HTML.Text(input.kind)
                            }
                            .css
                            .color(style.borderColor)

                            Markdown.Rendering.Replay(actions: input.children)
                        }
                    }
                    .css
                    .color(DarkModeColor.offBlack)
                    .backgroundColor(style.backgroundColor)
                    .border(width: .px(2), style: .solid, color: style.borderColor)
                    .borderRadius(W3C.CSS.BorderRadius.uniform(.px(6)))
                    .margin(W3C.CSS.Margin.sides(vertical: .rem(0.5), horizontal: .zero))
                    .padding(W3C.CSS.Padding.sides(vertical: .rem(1), horizontal: .rem(1.5)))
                }
            }
            return Markdown.Rendering.capture {
                Markdown.Diagnostic(level: level) {
                    Markdown.Rendering.Replay(actions: input.children)
                }
                .css
                .paddingLeft(W3C.CSS.PaddingLeft.rem(1))
                .paddingRight(W3C.CSS.PaddingRight.rem(1))
            }
        }
    }
}
