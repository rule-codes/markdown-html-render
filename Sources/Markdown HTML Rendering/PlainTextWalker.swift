extension String {

    public init(stripping markup: some Markdown.Syntax.Markup) {
        var walker = PlainTextWalker()
        walker.visit(markup)
        self = walker.text
    }

    public init(stripping markdown: String) {
        self.init(stripping: Markdown.Syntax.Document(parsing: markdown))
    }
}

private struct PlainTextWalker: Markdown.Syntax.MarkupWalker {
    var text = ""
}

extension PlainTextWalker {
    mutating func visitEmphasis(_ emphasis: Markdown.Syntax.Emphasis) {
        text.append(emphasis.plainText)
    }
    mutating func visitHeading(_ heading: Markdown.Syntax.Heading) {
        text.append(heading.plainText)
    }
    mutating func visitInlineCode(_ inlineCode: Markdown.Syntax.InlineCode) {
        text.append(inlineCode.code)
    }
    mutating func visitLineBreak(_ lineBreak: Markdown.Syntax.LineBreak) {
        text.append(" ")
    }
    mutating func visitLink(_ link: Markdown.Syntax.Link) {
        text.append(link.plainText)
    }
    mutating func visitListItem(_ listItem: Markdown.Syntax.ListItem) {
        for child in listItem.children { visit(child) }
    }
    mutating func visitSoftBreak(_ softBreak: Markdown.Syntax.SoftBreak) {
        text.append(" ")
    }
    mutating func visitStrong(_ strong: Markdown.Syntax.Strong) {
        text.append(strong.plainText)
    }
    mutating func visitText(_ text: Markdown.Syntax.Text) {
        self.text.append(text.plainText)
    }
    mutating func visitUnorderedList(_ unorderedList: Markdown.Syntax.UnorderedList) {
        for child in unorderedList.children { visit(child) }
    }
}
