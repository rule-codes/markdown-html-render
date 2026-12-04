import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Rendering.Code {
    public struct Block: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.Code.Block {
    private static let preFrame = Markdown.Rendering.Frame {
        WHATWG.HTML.PreformattedText.Element {
            Markdown.Rendering.Frame.Placeholder()
        }
        .css
        .color(DarkModeColor.text.primary)
        .margin(W3C.CSS.Margin.zero)
        .marginBottom(W3C.CSS.MarginBottom.rem(0.5))
        .overflowX(W3C.CSS.OverflowX.auto)
        .padding(W3C.CSS.Padding.sides(vertical: .rem(1), horizontal: .rem(1.5)))
        .borderRadius(W3C.CSS.BorderRadius.px(6))
    }

    public static var `default`: Self {
        .init { input in
            var inner: [Renderer.Document.Action] = []
            if let lang = input.language {
                inner.append(.attribute(set: "class", value: "language-\(lang)"))
            }
            inner.append(
                .push(.element(tagName: "code", isBlock: false, isVoid: false, isPreElement: false))
            )
            inner.append(.text(input.code))
            inner.append(.pop(.element(isBlock: false)))

            var attributes: [Renderer.Document.Action] = []
            if let highlightLines = input.highlightLines {
                attributes.append(.attribute(set: "data-line", value: highlightLines))
            }

            return preFrame.applying(children: inner, attributes: attributes)
        }
    }
}

extension Markdown.Rendering {
    @available(*, deprecated, renamed: "Markdown.Rendering.Code.Block")
    public typealias CodeBlock = Markdown.Rendering.Code.Block
}
