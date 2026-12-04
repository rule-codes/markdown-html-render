import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Rendering {
    public struct List: Sendable {
        public var render: @Sendable (Input) -> [Renderer.Document.Action]

        public init(render: @escaping @Sendable (Input) -> [Renderer.Document.Action]) {
            self.render = render
        }
    }
}

extension Markdown.Rendering.List {
    public struct Input: Sendable {
        public let isOrdered: Bool
        public let children: [Markdown.Rendering.Action]

        public init(isOrdered: Bool, children: [Markdown.Rendering.Action]) {
            self.isOrdered = isOrdered
            self.children = children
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

    public static var defaultOrdered: Self {
        .init { input in orderedFrame.applying(children: input.children) }
    }

    public static var defaultUnordered: Self {
        .init { input in unorderedFrame.applying(children: input.children) }
    }
}
