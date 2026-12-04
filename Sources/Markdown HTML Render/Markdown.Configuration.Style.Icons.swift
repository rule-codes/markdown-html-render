import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Configuration.Style {

    public struct Icons: Sendable {
        public var link: @Sendable () -> WHATWG.HTML.AnyView
        public var diagnostic: @Sendable (Markdown.Diagnostic.Icon.Kind) -> WHATWG.HTML.AnyView

        public init(
            link: @escaping @Sendable () -> WHATWG.HTML.AnyView,
            diagnostic: @escaping @Sendable (Markdown.Diagnostic.Icon.Kind) -> WHATWG.HTML.AnyView
        ) {
            self.link = link
            self.diagnostic = diagnostic
        }
    }
}

extension Markdown.Configuration.Style.Icons {

    public static var `default`: Self {
        .init(
            link: {
                WHATWG.HTML.AnyView {
                    Markdown.Rendering.Link.Icon()
                }
            },
            diagnostic: { kind in
                WHATWG.HTML.AnyView {
                    switch kind {
                    case .error:
                        Markdown.Diagnostic.Icon.error

                    case .failure:
                        Markdown.Diagnostic.Icon.failure

                    case .warning:
                        Markdown.Diagnostic.Icon.warning
                    }
                }
            }
        )
    }
}

extension Markdown.Configuration.Style.Icons {
    @available(*, deprecated, renamed: "Markdown.Diagnostic.Icon.Kind")
    public typealias DiagnosticIconKind = Markdown.Diagnostic.Icon.Kind
}
