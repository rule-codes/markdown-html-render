import CSS_HTML_Rendering
import HTML_Rendering
@_spi(DynamicHTML) import HTML_Rendering_Core
import Ownership
import Renderer
import Renderer_Document

extension Markdown.Rendering.Frame {

    public struct Placeholder: WHATWG.HTML.View, Sendable {
        public init() {}
    }
}

extension Markdown.Rendering.Frame.Placeholder {
    public var body: some WHATWG.HTML.View { WHATWG.HTML.Empty() }

    public static func _render(
        _ view: borrowing Self,
        context: inout Renderer::Renderer.Document.Context
    ) {

        context.splice([])
    }
}
