import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
public import HTML_Render
import Layout

extension Markdown {
    public struct Diagnostic {
        let level: Diagnostic.Level

        public init(level: Diagnostic.Level) {
            self.level = level
        }
    }
}

extension Markdown.Diagnostic {
    public func callAsFunction<Message: WHATWG.HTML.View>(
        @WHATWG.HTML.Builder _ message: () -> Message
    ) -> some WHATWG.HTML.View {
        WHATWG.HTML.ContentDivision.Element {
            CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.horizontal(spacing: 0) {
                WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.ContentDivision.Element {
                        self.level.icon
                    }
                    .css
                    .inlineStyle(
                        W3C.CSS.Filter.property,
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
                .color(self.level.iconColor)
                .backgroundColor(self.level.backgroundColor)
                .padding(W3C.CSS.Padding.sides(top: .px(8), right: .px(8), bottom: .px(7), left: .px(8)))

                WHATWG.HTML.ContentDivision.Element {
                    CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.vertical(spacing: 0.5.rem) {
                        message()
                    }
                    .class("diagnostic")
                }
                .css
                .backgroundColor(self.level.detailBackgroundColor)

                .flexGrow()
                .padding(.px(8))
            }
            .css
            .borderRadius(.uniform(.px(8)))
            .border(
                width: .px(0.5),
                style: .solid,
                color: self.level.backgroundColor.opacity(0.27)
            )
            .overflow(W3C.CSS.Overflow.hidden)
        }
        .css
        .inlineStyle(
            "filter",
            """
            drop-shadow(0 0 2px rgba(0,0,0,0.2)) \
            drop-shadow(0 1px 0 rgba(0,0,0,0.2))
            """
        )
    }
}
