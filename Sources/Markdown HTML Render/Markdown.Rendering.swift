import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core
import Ownership
public import Renderer
public import Renderer_Document

extension Markdown {

    public struct Rendering: Sendable {
        public var heading: Heading
        public var paragraph: Paragraph
        public var codeBlock: Code.Block
        public var blockQuote: Quote
        public var emphasis: Emphasis
        public var strong: Strong
        public var strikethrough: Strikethrough
        public var inlineCode: Code.Inline
        public var link: Link
        public var image: Image
        /// The renderer of a list and of its items; ``List/Input/isOrdered`` tells an ordered
        /// list from an unordered one.
        public var list: List
        public var table: Table
        public var text: Text
        public var `break`: Break

        public init(
            heading: Heading = .default,
            paragraph: Paragraph = .default,
            codeBlock: Code.Block = .default,
            blockQuote: Quote = .default,
            emphasis: Emphasis = .default,
            strong: Strong = .default,
            strikethrough: Strikethrough = .default,
            inlineCode: Code.Inline = .default,
            link: Link = .default,
            image: Image = .default,
            list: List = .default,
            table: Table = .default,
            text: Text = .default,
            break: Break = .default
        ) {
            self.heading = heading
            self.paragraph = paragraph
            self.codeBlock = codeBlock
            self.blockQuote = blockQuote
            self.emphasis = emphasis
            self.strong = strong
            self.strikethrough = strikethrough
            self.inlineCode = inlineCode
            self.link = link
            self.image = image
            self.list = list
            self.table = table
            self.text = text
            self.break = `break`
        }
    }
}

extension Markdown.Rendering {

    public typealias Action = Renderer::Renderer.Document.Action

    public static var `default`: Self { .init() }
}

extension Markdown.Rendering {

    static func capture<V: WHATWG.HTML.View>(
        @WHATWG.HTML.Builder _ content: () -> V
    ) -> [Action] {
        let buffer = Ownership.Mutable<[Renderer::Renderer.Document.Action]>([])
        var ctx = Renderer::Renderer.Document.Context.capturing(into: buffer)
        ctx.render(content())
        return buffer.value
    }
}

extension Markdown.Rendering {
    @available(
        *,
        deprecated,
        message: "orderedList: and unorderedList: are one list:, listItem: is its item:, and thematicBreak:, lineBreak: and softBreak: are break: .init(line:soft:thematic:)"
    )
    @_disfavoredOverload
    public init(
        heading: Heading = .default,
        paragraph: Paragraph = .default,
        codeBlock: Code.Block = .default,
        blockQuote: Quote = .default,
        emphasis: Emphasis = .default,
        strong: Strong = .default,
        strikethrough: Strikethrough = .default,
        inlineCode: Code.Inline = .default,
        link: Link = .default,
        image: Image = .default,
        orderedList: List = .defaultOrdered,
        unorderedList: List = .defaultUnordered,
        listItem: List.Item = .default,
        table: Table = .default,
        text: Text = .default,
        thematicBreak: Break.Thematic = .default,
        lineBreak: Break.Line = .default,
        softBreak: Break.Soft = .default
    ) {
        self.init(
            heading: heading,
            paragraph: paragraph,
            codeBlock: codeBlock,
            blockQuote: blockQuote,
            emphasis: emphasis,
            strong: strong,
            strikethrough: strikethrough,
            inlineCode: inlineCode,
            link: link,
            image: image,
            list: List(item: listItem) { input in
                input.isOrdered ? orderedList.render(input) : unorderedList.render(input)
            },
            table: table,
            text: text,
            break: Break(line: lineBreak, soft: softBreak, thematic: thematicBreak)
        )
    }

    @available(*, deprecated, message: "one list renders ordered and unordered lists; List.Input.isOrdered tells them apart")
    public var orderedList: List {
        get { list }
        set {
            let current = list
            list = List(item: current.item) { input in
                input.isOrdered ? newValue.render(input) : current.render(input)
            }
        }
    }

    @available(*, deprecated, message: "one list renders ordered and unordered lists; List.Input.isOrdered tells them apart")
    public var unorderedList: List {
        get { list }
        set {
            let current = list
            list = List(item: current.item) { input in
                input.isOrdered ? current.render(input) : newValue.render(input)
            }
        }
    }

    @available(*, deprecated, renamed: "list.item")
    public var listItem: List.Item {
        get { list.item }
        set { list.item = newValue }
    }

    @available(*, deprecated, renamed: "break.thematic")
    public var thematicBreak: Break.Thematic {
        get { self.break.thematic }
        set { self.break.thematic = newValue }
    }

    @available(*, deprecated, renamed: "break.line")
    public var lineBreak: Break.Line {
        get { self.break.line }
        set { self.break.line = newValue }
    }

    @available(*, deprecated, renamed: "break.soft")
    public var softBreak: Break.Soft {
        get { self.break.soft }
        set { self.break.soft = newValue }
    }
}
