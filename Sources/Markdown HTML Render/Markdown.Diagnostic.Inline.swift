import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Render
import Layout

extension Markdown.Diagnostic {
    public struct Inline: WHATWG.HTML.View {
        public let level: Markdown.Diagnostic.Level
        public let message: String

        public init(level: Markdown.Diagnostic.Level, message: String) {
            self.level = level
            self.message = message
        }
    }
}

extension Markdown.Diagnostic.Inline {
    public var body: some WHATWG.HTML.View {
        CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.vertical(alignment: .fill) {
            CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.horizontal(spacing: 0.05.rem) {
                WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.ContentDivision.Element {
                        level.icon
                    }
                    .css
                    .inlineStyle(
                        "filter",
                        """
                        drop-shadow(1px 0 0 white) \
                        drop-shadow(-1px 0 0 white) \
                        drop-shadow(0 1px 0 white) \
                        drop-shadow(0 -1px 0 white)
                        """
                    )
                    .width(.px(14))
                }
                .css
                .color(level.iconColor)
                .backgroundColor(level.backgroundColor)
                .padding(
                    W3C.CSS.Padding.sides(top: .px(4), right: .px(10), bottom: .px(3), left: .px(10))
                )

                WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.Text(message)
                }
                .css
                .backgroundColor(level.backgroundColor)

                .title(message)
                .css
                .minWidth(0)
                .maxWidth(.px(500))
                .flexGrow(1)
                .flexShrink(1)
                .flexBasis(W3C.CSS.FlexBasis.auto)
                .padding(
                    W3C.CSS.Padding.sides(top: .px(3), right: .px(30), bottom: .px(3), left: .px(8))
                )
                .inlineStyle("text-overflow", "ellipsis")
                .overflow(W3C.CSS.Overflow.hidden)
                .inlineStyle("white-space", "nowrap")
            }
            .css
            .inlineStyle("border-radius", "3px 0 0 3px")
            .overflow(W3C.CSS.Overflow.hidden)
        }
    }
}
