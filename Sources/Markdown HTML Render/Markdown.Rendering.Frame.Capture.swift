import CSS_HTML_Rendering
import HTML_Render
import Ownership
import Renderer
import Renderer_Document

extension Markdown.Rendering.Frame {
    struct Capture {
        var actions: [Renderer::Renderer.Document.Action] = []
        var childrenIndex: Int? = nil
    }
}
