import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Render
import Layout

extension Markdown.Rendering {
    public struct Image: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Image {
    public static var `default`: Self {
        .init { input in
            guard let source = input.source else { return [] }
            return Markdown.Rendering.capture {
                CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.vertical(alignment: .center) {
                    WHATWG.HTML.Anchor.Element(href: .init(value: source)) {
                        WHATWG.HTML.Image.Element(
                            src: .init(value: source),
                            alt: .init(value: input.alt ?? "")
                        )
                        .css
                        .marginTop(W3C.CSS.MarginTop.zero)
                        .marginBottom(W3C.CSS.MarginBottom.zero)
                        .marginLeft(W3C.CSS.MarginLeft.rem(1))
                        .marginRight(W3C.CSS.MarginRight.rem(1))
                        .borderRadius(W3C.CSS.BorderRadius.uniform(.px(6)))
                    }
                }
            }
        }
    }
}
