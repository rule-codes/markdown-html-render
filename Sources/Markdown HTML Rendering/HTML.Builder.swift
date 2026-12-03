import HTML_Rendering_Core

extension WHATWG.HTML.Builder {
    @_disfavoredOverload
    static func buildExpression(_ expression: some WHATWG.HTML.View) -> WHATWG.HTML.AnyView {
        WHATWG.HTML.AnyView(expression)
    }

    @_disfavoredOverload
    static func buildFinalResult(_ component: some WHATWG.HTML.View) -> WHATWG.HTML.AnyView {
        WHATWG.HTML.AnyView(component)
    }
}
