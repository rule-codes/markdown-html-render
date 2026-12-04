import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
import Layout

extension Markdown.Configuration.Directives.Directive {

    public enum Result: Sendable {

        case rendered(WHATWG.HTML.AnyView)

        case useDefault

        case suppress
    }
}
