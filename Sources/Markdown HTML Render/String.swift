public import CommonMark

extension String {

    public init(stripping blocks: [CommonMark.Block]) {
        var text = ""
        for block in blocks {
            text += Self.stripping(block)
        }
        self = text
    }

    public init(stripping markdown: String) {
        self.init(stripping: Markdown.parser.parse(markdown).blocks)
    }

    static func stripping(_ block: CommonMark.Block) -> String {
        switch block {
        case .paragraph(let content):
            return stripping(content)

        case .heading(let heading):
            return stripping(heading.content)

        case .list(let list):
            var text = ""
            for item in list.items {
                text += String(stripping: item.blocks)
            }
            return text

        case .quote(let blocks):
            return String(stripping: blocks)

        case .thematicBreak, .code, .html, .extension:
            return ""
        }
    }

    static func stripping(_ inlines: [CommonMark.Inline]) -> String {
        var text = ""
        for inline in inlines {
            if case .html = inline { continue }
            text += inline.plainText
        }
        return text
    }
}
