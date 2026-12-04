import Markdown_HTML_Rendering
import Testing

extension `Markdown Tests`.Test.Integration {
    @Suite
    struct `TableOfContents` {
        @Test
        func `extracts headings with timestamps from markdown`() {
            let toc = Markdown.sections(
                in: """
                    # Section 1
                    @T(0:00)
                    Content
                    ## Section 1.1
                    @T(1:00)
                    More content
                    # Section 2
                    @T(2:00)
                    Final content
                    """
            )
            #expect(toc.count == 3)
            #expect(toc[0].title == "Section 1")
            #expect(toc[0].level == 1)
            #expect(toc[1].title == "Section 1.1")
            #expect(toc[1].level == 2)
            #expect(toc[2].title == "Section 2")
            #expect(toc[2].level == 1)
        }

        @Test
        func `headings without timestamps not in table of contents`() {
            let toc = Markdown.sections(
                in: """
                    # Section 1
                    Content
                    ## Section 1.1
                    More content
                    """
            )
            #expect(toc.isEmpty)
        }

        @Test
        func `empty markdown returns empty table of contents`() {
            let toc = Markdown.sections(in: "")
            #expect(toc.isEmpty)
        }

        @Test
        func `markdown without headings returns empty`() {
            let toc = Markdown.sections(in: "Just a paragraph of text.")
            #expect(toc.isEmpty)
        }

        @Test
        func `headings get unique slugs`() {
            let toc = Markdown.sections(
                in: """
                    # Hello
                    @T(0:00)
                    Text
                    # Hello
                    @T(1:00)
                    Text
                    """
            )
            #expect(toc.count == 2)
            #expect(toc[0].id != toc[1].id)
            #expect(toc[0].id == "hello")
            #expect(toc[1].id == "hello-1")
        }

        @Test
        func `table of contents with timestamps`() {
            let toc = Markdown.sections(
                in: """
                    # Section 1
                    @T(0:00)
                    Content
                    ## Section 1.1
                    @T(1:00)
                    More content
                    # Section 2
                    @T(2:00)
                    Final content
                    """
            )
            #expect(toc.count == 3)
            #expect(toc[0].timestamp?.duration == 0)
            #expect(toc[1].timestamp?.duration == 60)
            #expect(toc[2].timestamp?.duration == 120)
        }
    }

    @Suite
    struct `MarkdownRendering` {
        @Test
        func `markdown init with builder produces view`() {
            let markdown = Markdown { "# Hello World" }
            _ = markdown
        }

        @Test
        func `markdown with custom configuration`() {
            let config = Markdown.Configuration(
                slugGenerator: .prefixed("test")
            )
            let toc = Markdown.sections(
                in: "# Hello\n@T(0:00)\nContent",
                configuration: config
            )
            #expect(toc.first?.id == "test-hello")
        }
    }

    @Suite
    struct `Diagnostic Style` {
        @Test
        func `default diagnostic style resolves standard names`() {
            let style = Markdown.Configuration.Style.Diagnostic.default
            #expect(style.level("Error") != nil)
            #expect(style.level("Warning") != nil)
            #expect(style.level("Expected Failure") != nil)
            #expect(style.level("Failed") != nil)
            #expect(style.level("Runtime Warning") != nil)
        }

        @Test
        func `default diagnostic style returns nil for unknown`() {
            let style = Markdown.Configuration.Style.Diagnostic.default
            #expect(style.level("Unknown") == nil)
            #expect(style.level("Note") == nil)
        }

        @Test
        func `adding custom diagnostic level`() {
            let style = Markdown.Configuration.Style.Diagnostic.default
                .adding("Custom", .error)
            #expect(style.level("Custom") != nil)
            #expect(style.level("Error") != nil)
        }
    }

    @Suite
    struct `Quote Style` {
        @Test
        func `default block quote style resolves standard names`() {
            let style = Markdown.Configuration.Style.Quote.default
            let warning = style.style("Warning")
            _ = warning.backgroundColor
            _ = warning.borderColor
        }

        @Test
        func `adding custom block quote style`() {
            let style = Markdown.Configuration.Style.Quote.default
                .adding(
                    "Custom",
                    backgroundColor: .background.info,
                    borderColor: .border.info
                )
            let custom = style.style("Custom")
            _ = custom.backgroundColor
        }
    }
}

extension `Markdown Tests`.Test.Integration {
    @Suite
    struct `Image Rendering` {
        @Test
        func `default image renderer takes alt from the Markdown alt text`() {
            let actions = Markdown.Rendering.Image.default.render(
                .init(source: "pipeline.png", alt: "A diagram of the pipeline", title: nil)
            )
            #expect(String(describing: actions).contains("A diagram of the pipeline"))
        }

        @Test
        func `default image renderer does not use the title as alt`() {
            let actions = Markdown.Rendering.Image.default.render(
                .init(source: "pipeline.png", alt: nil, title: "Hover title")
            )
            #expect(!String(describing: actions).contains("Hover title"))
        }
    }

    @Suite
    struct `BlockQuote Rendering` {
        @Test
        func `default block quote renderer uses the configured style`() {
            let configured = Markdown.Configuration.Style.Quote.default
                .adding("Custom", backgroundColor: .background.warning, borderColor: .border.warning)
            let withDefault = Markdown.Rendering.Quote.default.render(
                .init(kind: "Custom", children: [], isDiagnostic: false, diagnosticLevel: nil)
            )
            let withConfigured = Markdown.Rendering.Quote.default.render(
                .init(
                    kind: "Custom",
                    children: [],
                    isDiagnostic: false,
                    diagnosticLevel: nil,
                    style: configured
                )
            )
            #expect(String(describing: withDefault) != String(describing: withConfigured))
        }

        @Test
        func `default block quote renderer output is unchanged for the default style`() {
            let input = Markdown.Rendering.Quote.Input(
                kind: "Tip",
                children: [],
                isDiagnostic: false,
                diagnosticLevel: nil,
                style: .default
            )
            let first = Markdown.Rendering.Quote.default.render(input)
            let second = Markdown.Rendering.Quote.default.render(
                .init(kind: "Tip", children: [], isDiagnostic: false, diagnosticLevel: nil)
            )
            #expect(String(describing: first) == String(describing: second))
        }
    }

    @Suite
    struct `List Rendering` {
        @Test
        func `default list renderer renders an ordered list as ol and an unordered list as ul`() {
            let ordered = Markdown.Rendering.List.default.render(
                .init(isOrdered: true, children: [])
            )
            let unordered = Markdown.Rendering.List.default.render(
                .init(isOrdered: false, children: [])
            )
            #expect(String(describing: ordered).contains(#"tagName: "ol""#))
            #expect(String(describing: unordered).contains(#"tagName: "ul""#))
        }

        @Test
        func `default rendering keeps the item renderer under the list renderer`() {
            let rendering = Markdown.Rendering()
            let item = rendering.list.item.render(.init(children: []))
            #expect(String(describing: item).contains(#"tagName: "li""#))
        }
    }
}
