import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Configuration.Style {

    public struct Diagnostic: Sendable {
        public var level: @Sendable (_ name: String) -> Markdown.Diagnostic.Level?

        public init(_ level: @escaping @Sendable (_ name: String) -> Markdown.Diagnostic.Level?) {
            self.level = level
        }
    }
}

extension Markdown.Configuration.Style.Diagnostic {
    public static var `default`: Self {
        .init { name in
            switch name {
            case "Error": return .error
            case "Expected Failure": return .knownIssue
            case "Failed": return .issue
            case "Runtime Warning": return .runtimeWarning
            case "Warning": return .warning
            default: return nil
            }
        }
    }

    public func adding(_ name: String, _ diagnosticLevel: Markdown.Diagnostic.Level) -> Self {
        Markdown.Configuration.Style.Diagnostic { n in
            if n == name { return diagnosticLevel }
            return self.level(n)
        }
    }
}

extension Markdown.Configuration.Style {
    @available(*, deprecated, renamed: "Markdown.Configuration.Style.Diagnostic")
    public typealias DiagnosticStyle = Markdown.Configuration.Style.Diagnostic
}
