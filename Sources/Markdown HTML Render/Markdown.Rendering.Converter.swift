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
        for block in Apple.DocC.Aside.read(document.blocks) {
            if previewOnly && sections.count > 1 { break }
            actions.append(contentsOf: render(CommonMark.HTML.nodes([block])))
        }
        return actions
    }

    mutating func render(_ blocks: [CommonMark.Block]) -> Actions {
        render(CommonMark.HTML.nodes(Apple.DocC.Aside.read(blocks)))
    }

    mutating func render(_ nodes: [CommonMark.HTML.Node]) -> Actions {
        var actions: Actions = []
        for node in nodes {
            actions.append(contentsOf: render(node))
        }
        return actions
    }

    mutating func render(_ node: CommonMark.HTML.Node) -> Actions {
        switch node {
        case .element(let element, let children):
            return render(element, children: children)

        case .text(let text):
            return rendering.text.render(.init(text: text))

        case .raw(let html):
            return [.raw(html.utf8.map { .init(bitPattern: $0) })]

        case .block(let node):
            if let directive = node as? Apple.DocC.Directive {
                return render(directive)
            }
            if let aside = node as? Apple.DocC.Aside {
                return render(aside)
            }
            return render(extension: node)

        case .inline(let node):
            return render(extension: node)
        }
    }

    mutating func render(_ element: CommonMark.HTML.Element, children: [CommonMark.HTML.Node]) -> Actions {
        switch element {
        case .paragraph:
            return rendering.paragraph.render(.init(children: render(children)))

        case .heading(let heading):
            let plainText = String(Self.plainText(children).map { $0 == "\n" ? " " : $0 })
            let slug = generateSlug(for: plainText)
            currentSection = (title: plainText, id: slug, level: heading.level)
            return rendering.heading.render(
                .init(
                    level: heading.level,
                    slug: slug,
                    plainText: plainText,
                    children: render(children)
                )
            )

        case .thematicBreak:
            return rendering.break.thematic.render()

        case .preformattedText:
            var info: Substring?
            var code: [CommonMark.HTML.Node] = children
            if case .element(.code(_, let `class`), let content)? = children.first {
                info = `class`.map { $0.description.dropFirst("language-".count) }
                code = content
            }
            let parts = info?.split(separator: ":", maxSplits: 2)
            return rendering.codeBlock.render(
                .init(
                    language: parts?.first.map(String.init),
                    code: Self.plainText(code),
                    highlightLines: parts?.dropFirst().first.map(String.init)
                )
            )

        case .code:
            return rendering.inlineCode.render(.init(code: Self.plainText(children)))

        case .blockQuote:
            return render(Apple.DocC.Aside(kind: .note, blocks: []), children: render(children))

        case .unorderedList:
            return rendering.list.render(.init(isOrdered: false, children: render(children)))

        case .orderedList:
            return rendering.list.render(.init(isOrdered: true, children: render(children)))

        case .listItem:
            return rendering.list.item.render(.init(children: render(children)))

        case .emphasis:
            return rendering.emphasis.render(.init(children: render(children)))

        case .strongImportance:
            return rendering.strong.render(.init(children: render(children)))

        case .anchor(let anchor, let title):
            let destination = anchor.href?.description ?? ""
            return rendering.link.render(
                .init(
                    destination: destination.isEmpty ? nil : destination,
                    title: title?.description,
                    children: render(children)
                )
            )

        case .image(let image, let title):
            let source = image.src?.description ?? ""
            return rendering.image.render(
                .init(
                    source: source.isEmpty ? nil : source,
                    alt: image.alt?.description,
                    title: title?.description
                )
            )

        case .lineBreak:
            return rendering.break.line.render()
        }
    }

    mutating func render(_ aside: Apple.DocC.Aside) -> Actions {
        render(aside, children: render(aside.blocks))
    }

    func render(_ aside: Apple.DocC.Aside, children: Actions) -> Actions {
        let diagnosticLevel = configuration.style.diagnostic.level(aside.kind.name)
        return rendering.blockQuote.render(
            .init(
                kind: aside.kind.displayName,
                children: children,
                isDiagnostic: diagnosticLevel != nil,
                diagnosticLevel: diagnosticLevel,
                style: configuration.style.blockQuote
            )
        )
    }

    static func plainText(_ nodes: [CommonMark.HTML.Node]) -> String {
        var text = ""
        for node in nodes {
            switch node {
            case .element(.image(let image, _), _):
                text += image.alt?.description ?? ""

            case .element(.lineBreak, _):
                break

            case .element(_, let children):
                text += plainText(children)

            case .text(let content), .raw(let content):
                text += content

            case .inline(let node):
                text += node.plainText

            case .block:
                break
            }
        }
        return text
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
