import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Rendering {
    public struct List: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]
        /// The renderer of each item of the list.
        public var item: Item

        public init(
            item: Item = .default,
            render: @escaping @Sendable (Input) -> [Renderer.Document.Action]
        ) {
            self.item = item
            self.render = render
        }
    }
}

extension Markdown.Rendering.List {
    private static let orderedFrame = Markdown.Rendering.Frame {
        WHATWG.HTML.OrderedList.Element {
            Markdown.Rendering.Frame.Placeholder()
        }
        .css
        .display(W3C.CSS.Display.flex)
        .flexDirection(W3C.CSS.FlexDirection.column)
        .rowGap(W3C.CSS.RowGap.length(.rem(0.5)))
    }

    private static let unorderedFrame = Markdown.Rendering.Frame {
        WHATWG.HTML.UnorderedList.Element {
            Markdown.Rendering.Frame.Placeholder()
        }
        .css
        .display(W3C.CSS.Display.flex)
        .flexDirection(W3C.CSS.FlexDirection.column)
        .rowGap(W3C.CSS.RowGap.length(.rem(0.5)))
        .marginTop(W3C.CSS.MarginTop.zero)
        .marginBottom(W3C.CSS.MarginBottom.zero)
    }

    /// Renders an ordered list as `ol` and an unordered list as `ul`, by ``Input/isOrdered``.
    public static var `default`: Self {
        .init { input in
            (input.isOrdered ? orderedFrame : unorderedFrame).applying(children: input.children)
        }
    }
}

extension Markdown.Rendering.List {
    @available(*, deprecated, renamed: "default")
    public static var defaultOrdered: Self {
        .init { input in orderedFrame.applying(children: input.children) }
    }

    @available(*, deprecated, renamed: "default")
    public static var defaultUnordered: Self {
        .init { input in unorderedFrame.applying(children: input.children) }
    }
}
