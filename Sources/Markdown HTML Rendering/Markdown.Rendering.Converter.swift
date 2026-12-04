import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core
import Renderer
import Renderer_Document
import Standard_Library_Extensions

extension Markdown.Rendering {

    struct Converter: Markdown.Syntax.MarkupVisitor {
        let rendering: Markdown.Rendering
        let configuration: Markdown.Configuration
        let previewOnly: Bool

        private var currentTimestamp: Markdown.Timestamp?
        private var currentSection: (title: String, id: String, level: Int)?
        private var existingSlugs: Swift.Set<String> = []
        var sections: [Markdown.Section] = []

        init(
            configuration: Markdown.Configuration,
            rendering: Markdown.Rendering,
            previewOnly: Bool
        ) {
            self.rendering = rendering
            self.configuration = configuration
            self.previewOnly = previewOnly
        }
    }
}

extension Markdown.Rendering.Converter {
    typealias Result = [Renderer.Document.Action]

    mutating func defaultVisit(
        _ markup: any Markdown.Syntax.Markup
    ) -> [Renderer.Document.Action] {
        var actions: [Renderer.Document.Action] = []
        for child in markup.children {
            if previewOnly && sections.count > 1 { break }
            actions.append(contentsOf: visit(child))
        }
        return actions
    }

    mutating func visitText(
        _ text: Markdown.Syntax.Text
    ) -> [Renderer.Document.Action] {
        rendering.text.render(.init(text: text.string))
    }

    mutating func visitHeading(
        _ heading: Markdown.Syntax.Heading
    ) -> [Renderer.Document.Action] {
        let slug = generateSlug(for: heading.plainText)
        currentSection = (title: heading.plainText, id: slug, level: heading.level)

        var childActions: [Renderer.Document.Action] = []
        for child in heading.children {
            childActions.append(contentsOf: visit(child))
        }

        return rendering.heading.render(
            .init(
                level: heading.level,
                slug: slug,
                plainText: heading.plainText,
                children: childActions
            )
        )
    }

    mutating func visitParagraph(
        _ paragraph: Markdown.Syntax.Paragraph
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in paragraph.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.paragraph.render(.init(children: childActions))
    }

    mutating func visitCodeBlock(
        _ codeBlock: Markdown.Syntax.CodeBlock
    ) -> [Renderer.Document.Action] {
        let languageInfo: (language: String?, highlightLines: String?)
        if let lang = codeBlock.language {
            let parts = lang.split(separator: ":", maxSplits: 2)
            languageInfo = (
                language: parts.first.map(String.init),
                highlightLines: parts.dropFirst().first.map(String.init)
            )
        } else {
            languageInfo = (nil, nil)
        }

        return rendering.codeBlock.render(
            .init(
                language: languageInfo.language,
                code: codeBlock.code,
                highlightLines: languageInfo.highlightLines
            )
        )
    }

    mutating func visitBlockQuote(
        _ blockQuote: Markdown.Syntax.BlockQuote
    ) -> [Renderer.Document.Action] {
        let aside = Markdown.Syntax.Aside(blockQuote)
        let kind = aside.kind.displayName
        // swift-linter:disable:next raw value access
        // REASON: Aside.Kind of swift-markdown gives its name only as rawValue; displayName differs for kinds such as SeeAlso.
        let diagnosticLevel = configuration.style.diagnostic.level(aside.kind.rawValue)

        var childActions: [Renderer.Document.Action] = []
        for child in aside.content {
            childActions.append(contentsOf: visit(child))
        }

        return rendering.blockQuote.render(
            .init(
                kind: kind,
                children: childActions,
                isDiagnostic: diagnosticLevel != nil,
                diagnosticLevel: diagnosticLevel,
                style: configuration.style.blockQuote
            )
        )
    }

    mutating func visitEmphasis(
        _ emphasis: Markdown.Syntax.Emphasis
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in emphasis.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.emphasis.render(.init(children: childActions))
    }

    mutating func visitStrong(
        _ strong: Markdown.Syntax.Strong
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in strong.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.strong.render(.init(children: childActions))
    }

    mutating func visitStrikethrough(
        _ strikethrough: Markdown.Syntax.Strikethrough
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in strikethrough.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.strikethrough.render(.init(children: childActions))
    }

    mutating func visitInlineCode(
        _ inlineCode: Markdown.Syntax.InlineCode
    ) -> [Renderer.Document.Action] {
        rendering.inlineCode.render(.init(code: inlineCode.code))
    }

    mutating func visitLink(
        _ link: Markdown.Syntax.Link
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in link.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.link.render(
            .init(
                destination: link.destination,
                title: link.title,
                children: childActions
            )
        )
    }

    mutating func visitImage(
        _ image: Markdown.Syntax.Image
    ) -> [Renderer.Document.Action] {
        rendering.image.render(
            .init(
                source: image.source,
                alt: image.plainText,
                title: image.title
            )
        )
    }

    mutating func visitOrderedList(
        _ orderedList: Markdown.Syntax.OrderedList
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in orderedList.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.list.render(.init(isOrdered: true, children: childActions))
    }

    mutating func visitUnorderedList(
        _ unorderedList: Markdown.Syntax.UnorderedList
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in unorderedList.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.list.render(.init(isOrdered: false, children: childActions))
    }

    mutating func visitListItem(
        _ listItem: Markdown.Syntax.ListItem
    ) -> [Renderer.Document.Action] {
        var childActions: [Renderer.Document.Action] = []
        for child in listItem.children {
            childActions.append(contentsOf: visit(child))
        }
        return rendering.list.item.render(.init(children: childActions))
    }

    mutating func visitTable(
        _ table: Markdown.Syntax.Table
    ) -> [Renderer.Document.Action] {
        let headActions = render(
            tagName: "th",
            cells: table.head.cells,
            columnAlignments: table.columnAlignments
        )

        var bodyActions: [Renderer.Document.Action] = []
        for row in table.body.rows {
            let rowCells = render(
                tagName: "td",
                cells: row.cells,
                columnAlignments: table.columnAlignments
            )
            bodyActions.append(
                .push(
                    .element(tagName: "tr", isBlock: true, isVoid: false, isPreElement: false)
                )
            )
            bodyActions.append(contentsOf: rowCells)
            bodyActions.append(.pop(.element(isBlock: true)))
        }

        return rendering.table.render(
            .init(
                head: headActions,
                body: bodyActions,
                hasHead: !table.head.isEmpty,
                hasBody: !table.body.isEmpty
            )
        )
    }

    private mutating func render(
        tagName: String,
        cells: some Swift.Sequence<Markdown.Syntax.Table.Cell>,
        columnAlignments: [Markdown.Syntax.Table.ColumnAlignment?]
    ) -> [Renderer.Document.Action] {
        var actions: [Renderer.Document.Action] = []
        var column = 0
        for cell in cells {
            if cell.colspan > 0 && cell.rowspan > 0 {
                actions.append(
                    .push(
                        .element(
                            tagName: tagName,
                            isBlock: false,
                            isVoid: false,
                            isPreElement: false
                        )
                    )
                )
                if let alignment = columnAlignments[column]?.attributeValue {
                    actions.append(.attribute(set: "align", value: alignment))
                }
                if cell.colspan != 1 {
                    actions.append(.attribute(set: "colspan", value: "\(cell.colspan)"))
                }
                if cell.rowspan != 1 {
                    actions.append(.attribute(set: "rowspan", value: "\(cell.rowspan)"))
                }
                for child in cell.children {
                    actions.append(contentsOf: visit(child))
                }
                actions.append(.pop(.element(isBlock: false)))
                column += Int(cell.colspan)
            }
        }
        return actions
    }

    mutating func visitLineBreak(
        _ lineBreak: Markdown.Syntax.LineBreak
    ) -> [Renderer.Document.Action] {
        rendering.break.line.render()
    }

    mutating func visitSoftBreak(
        _ softBreak: Markdown.Syntax.SoftBreak
    ) -> [Renderer.Document.Action] {
        rendering.break.soft.render()
    }

    mutating func visitThematicBreak(
        _ thematicBreak: Markdown.Syntax.ThematicBreak
    ) -> [Renderer.Document.Action] {
        rendering.break.thematic.render()
    }

    mutating func visitHTMLBlock(
        _ html: Markdown.Syntax.HTMLBlock
    ) -> [Renderer.Document.Action] {
        [.raw(html.rawHTML.utf8.map { .init(bitPattern: $0) })]
    }

    mutating func visitInlineHTML(
        _ inlineHTML: Markdown.Syntax.InlineHTML
    ) -> [Renderer.Document.Action] {
        [.raw(inlineHTML.rawHTML.utf8.map { .init(bitPattern: $0) })]
    }

    mutating func visitBlockDirective(
        _ blockDirective: Markdown.Syntax.BlockDirective
    ) -> [Renderer.Document.Action] {

        if blockDirective.name == "T" {
            let segments = blockDirective.argumentText.segments
                .map(\.trimmedText)
                .joined()
                .split(separator: ", ")

            if let segment = segments.first {
                let timestamp = Markdown.Timestamp(
                    format: String(segment),
                    speaker: segments.dropFirst().first.map { String($0) }
                )
                currentTimestamp = timestamp
                if let currentSection {
                    sections.append(
                        Markdown.Section(
                            title: currentSection.title,
                            id: currentSection.id,
                            level: currentSection.level,
                            timestamp: timestamp
                        )
                    )
                    self.currentSection = nil
                }
                return Markdown.Rendering.capture { timestamp }
            }
            return []
        }

        var mutableSelf = self
        var childActions: [Renderer.Document.Action] = []
        for child in blockDirective.children {
            childActions.append(contentsOf: mutableSelf.visit(child))
        }
        self = mutableSelf

        let childrenView = WHATWG.HTML.AnyView { Markdown.Rendering.Replay(actions: childActions) }

        let directive = Markdown.Configuration.Directives.Directive(
            name: blockDirective.name,
            rawArguments: blockDirective.argumentText.segments.map(\.trimmedText).joined(
                separator: " "
            ),
            arguments: parseArguments(from: blockDirective),
            children: childrenView
        )

        let result = configuration.directives.handler(directive)

        switch result {
        case .rendered(let view):
            return Markdown.Rendering.capture { view }

        case .suppress:
            return []

        case .useDefault:
            return childActions
        }
    }

    private mutating func generateSlug(for text: String) -> String {
        let slug = configuration.slugGenerator.generate(
            .init(text: text, existingSlugs: existingSlugs)
        )
        existingSlugs.insert(slug)
        return slug
    }

    private func parseArguments(
        from block: Markdown.Syntax.BlockDirective
    ) -> [String: String] {
        var result: [String: String] = [:]
        let text = block.argumentText.segments.map(\.trimmedText).joined()

        var remaining = text[...]
        while !remaining.isEmpty {
            remaining = remaining.drop { $0.isWhitespace || $0 == "," }
            guard !remaining.isEmpty else { break }

            guard let colonIndex = remaining.firstIndex(of: ":") else { break }
            let key = String(
                remaining[..<colonIndex].trimming(where: { $0.isWhitespace && !$0.isNewline })
            )
            remaining = remaining[remaining.index(after: colonIndex)...]

            remaining = remaining.drop { $0.isWhitespace }
            guard let firstChar = remaining.first else { break }

            if firstChar == "\"" || firstChar == "'" {
                let quote = firstChar
                remaining = remaining.dropFirst()
                if let endQuote = remaining.firstIndex(of: quote) {
                    result[key] = String(remaining[..<endQuote])
                    remaining = remaining[remaining.index(after: endQuote)...]
                }
            } else {
                let endIndex =
                    remaining.firstIndex { $0 == "," || $0.isWhitespace } ?? remaining.endIndex
                result[key] = String(remaining[..<endIndex])
                remaining = remaining[endIndex...]
            }
        }

        return result
    }
}

extension Markdown.Syntax.Table.ColumnAlignment {
    fileprivate var attributeValue: String {
        switch self {
        case .center: "center"
        case .left: "left"
        case .right: "right"
        }
    }
}
