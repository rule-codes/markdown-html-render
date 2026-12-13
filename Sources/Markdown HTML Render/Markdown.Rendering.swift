import CSS_HTML_Rendering
import CSS_Theming
import HTML_Render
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
