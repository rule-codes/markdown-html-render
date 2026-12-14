import Apple
import Apple_DocC
import CSS_HTML_Rendering
import CSS_Theming
import CommonMark
import HTML_Render
import Renderer
import Renderer_Document
import Standard_Library_Extensions

extension Markdown.Rendering {

    struct Converter {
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
    typealias Actions = [Renderer.Document.Action]

    mutating func render(_ document: CommonMark.Document) -> Actions {
        var actions: Actions = []
        for block in document.blocks {
            if previewOnly && sections.count > 1 { break }
            actions.append(contentsOf: render(block))
        }
        return actions
    }

    mutating func render(_ blocks: [CommonMark.Block]) -> Actions {
        var actions: Actions = []
        for block in blocks {
            actions.append(contentsOf: render(block))
        }
        return actions
    }

    mutating func render(_ inlines: [CommonMark.Inline]) -> Actions {
        var actions: Actions = []
        for inline in inlines {
            actions.append(contentsOf: render(inline))
        }
        return actions
    }

    mutating func render(_ block: CommonMark.Block) -> Actions {
        switch block {
        case .paragraph(let content):
            return rendering.paragraph.render(.init(children: render(content)))

        case .heading(let heading):
            let plainText = heading.content.plainText
            let slug = generateSlug(for: plainText)
            currentSection = (title: plainText, id: slug, level: heading.level)
            return rendering.heading.render(
                .init(
                    level: heading.level,
                    slug: slug,
                    plainText: plainText,
                    children: render(heading.content)
                )
            )

        case .thematicBreak:
            return rendering.break.thematic.render()

        case .code(let code):
            var language: String?
            var highlightLines: String?
            if let info = code.info {
                let parts = info.split(separator: ":", maxSplits: 2)
                language = parts.first.map(String.init)
                highlightLines = parts.dropFirst().first.map(String.init)
            }
            return rendering.codeBlock.render(
                .init(language: language, code: code.text, highlightLines: highlightLines)
            )

        case .html(let html):
            return [.raw((html + "\n").utf8.map { .init(bitPattern: $0) })]

        case .quote(let blocks):
            let aside = Apple.DocC.Aside(quote: blocks)
            let diagnosticLevel = configuration.style.diagnostic.level(aside.kind.name)
            return rendering.blockQuote.render(
                .init(
                    kind: aside.kind.displayName,
                    children: render(aside.blocks),
                    isDiagnostic: diagnosticLevel != nil,
                    diagnosticLevel: diagnosticLevel,
                    style: configuration.style.blockQuote
                )
            )

        case .list(let list):
            var items: Actions = []
            for item in list.items {
                let children = render(item.blocks)
                items.append(contentsOf: rendering.list.item.render(.init(children: children)))
            }
            let isOrdered: Bool
            if case .ordered = list.kind {
                isOrdered = true
            } else {
                isOrdered = false
            }
            return rendering.list.render(.init(isOrdered: isOrdered, children: items))

        case .extension(let node):
            if let directive = node as? Apple.DocC.Directive {
                return render(directive)
            }
            return render(extension: node)
        }
    }

    mutating func render(_ inline: CommonMark.Inline) -> Actions {
        switch inline {
        case .text(let text):
            return rendering.text.render(.init(text: text))

        case .code(let code):
            return rendering.inlineCode.render(.init(code: code))

        case .emphasis(let content):
            return rendering.emphasis.render(.init(children: render(content)))

        case .strong(let content):
            return rendering.strong.render(.init(children: render(content)))

        case .link(let link):
            return rendering.link.render(
                .init(
                    destination: link.destination.isEmpty ? nil : link.destination,
                    title: link.title,
                    children: render(link.content)
                )
            )

        case .image(let image):
            return rendering.image.render(
                .init(
                    source: image.source.isEmpty ? nil : image.source,
                    alt: image.description.plainText,
                    title: image.title
                )
            )

        case .html(let html):
            return [.raw(html.utf8.map { .init(bitPattern: $0) })]

        case .softBreak:
            return rendering.break.soft.render()

        case .lineBreak:
            return rendering.break.line.render()

        case .extension(let node):
            return render(extension: node)
        }
    }
}

extension Markdown.Rendering.Converter {
    mutating func render(_ directive: Apple.DocC.Directive) -> Actions {
        if directive.name == "T" {
            let segments = directive.arguments.joined().split(separator: ", ")
            guard let segment = segments.first else { return [] }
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

        var copy = self
        let childActions = copy.render(directive.blocks)
        self = copy

        let childrenView = WHATWG.HTML.AnyView { Markdown.Rendering.Replay(actions: childActions) }
        let handled = Markdown.Configuration.Directives.Directive(
            name: directive.name,
            rawArguments: directive.arguments.joined(separator: " "),
            arguments: Self.arguments(directive.arguments.joined()),
            children: childrenView
        )

        switch configuration.directives.handler(handled) {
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

    static func arguments(_ text: String) -> [String: String] {
        var result: [String: String] = [:]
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

extension Markdown.Rendering.Converter {
    mutating func render(extension node: any CommonMark.Block.Extension) -> Actions {
        []
    }

    mutating func render(extension node: any CommonMark.Inline.Extension) -> Actions {
        []
    }
}
