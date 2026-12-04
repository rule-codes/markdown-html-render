import CSS_HTML_Layout_Render
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering
import Layout

extension Markdown.Configuration.Directives {

    public struct Directive: Sendable {
        public let name: String
        public let rawArguments: String
        public let arguments: [String: String]
        public let children: WHATWG.HTML.AnyView

        public init(
            name: String,
            rawArguments: String,
            arguments: [String: String],
            children: WHATWG.HTML.AnyView
        ) {
            self.name = name
            self.rawArguments = rawArguments
            self.arguments = arguments
            self.children = children
        }
    }
}
