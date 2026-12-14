import Apple
import Apple_DocC
public import CommonMark
import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
@_spi(DynamicHTML) public import HTML_Render
import Layout
import Renderer
import Renderer_Document

public struct Markdown: HTML_Render::WHATWG.HTML.View {
    let markdownString: String
    let configuration: Configuration
    let rendering: Rendering
    let previewOnly: Bool

    public init(
        configuration: Configuration = .default,
        rendering: Rendering = .default,
        previewOnly: Bool = false,
        @Markdown.Builder _ markdown: () -> String
    ) {
        self.configuration = configuration
        self.rendering = rendering
        self.previewOnly = previewOnly
        self.markdownString = markdown()
    }
}

extension Markdown {
    public var body: some WHATWG.HTML.View { WHATWG.HTML.Empty() }

    private static let outerFrame = Rendering.Frame {
        WHATWG.HTML.ContentDivision.Element {
            CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.vertical(spacing: .rem(0.5)) {
                Rendering.Frame.Placeholder()
            }
        }
        .css
        .display(.block)
    }

    private static let outerFramePreview = Rendering.Frame {
        WHATWG.HTML.ContentDivision.Element {
            CSS_HTML_Layout_Render::CSS_HTML_Layout_Render.vertical(spacing: .rem(0.5)) {
                Rendering.Frame.Placeholder()
            }
            .css
            .inlineStyle(
                "mask-image",
                "linear-gradient(to bottom,black 50%,transparent 100%)"
            )
        }
        .css
        .display(.block)
    }

    public static func _render(
        _ view: borrowing Self,
        context: inout Renderer::Renderer.Document.Context
    ) {
        let document = Markdown.parser.parse(view.markdownString)

        var converter = Rendering.Converter(
            configuration: view.configuration,
            rendering: view.rendering,
            previewOnly: view.previewOnly
        )
        let contentActions = converter.render(document)

        let frame = view.previewOnly ? Self.outerFramePreview : Self.outerFrame
        context.interpret(markdown: frame.applying(children: contentActions))
    }
}

extension Markdown {
    public static let parser = CommonMark.Parser(
        starts: Apple.DocC.starts,
        punctuation: .smart
    )
}

extension Markdown {
    public static func sections(
        in markdown: String,
        rendering: Rendering = .default,
        configuration: Configuration = .default
    ) -> [Section] {
        var converter = Rendering.Converter(
            configuration: configuration,
            rendering: rendering,
            previewOnly: false
        )
        _ = converter.render(Markdown.parser.parse(markdown))
        return converter.sections
    }
}
