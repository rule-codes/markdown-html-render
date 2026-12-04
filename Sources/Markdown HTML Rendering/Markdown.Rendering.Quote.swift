import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core
import Layout

extension Markdown.Rendering {
    public struct Quote: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Quote {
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

extension Markdown.Rendering {
    @available(*, deprecated, renamed: "Markdown.Rendering.Quote")
    public typealias BlockQuote = Markdown.Rendering.Quote
}
