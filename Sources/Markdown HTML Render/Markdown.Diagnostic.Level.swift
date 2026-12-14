import Apple
import Apple_DocC
import CSS_HTML_Rendering
import CSS_Theming
import HTML_Render

extension Markdown.Diagnostic {

    public struct Level: Sendable {
        var icon: Markdown.Diagnostic.Icon
        var iconColor: CSS.Color
        var highlightColor: CSS.Color
        var underlineColor: CSS.Color?
        var backgroundColor: CSS.Color
        var detailBackgroundColor: CSS.Color
        var buttonBackgroundColor: CSS.Color
    }
}

extension Markdown.Diagnostic.Level {
    init?(aside: Apple.DocC.Aside) {
        switch aside.kind.name {
        case "Error": self = .error
        case "Expected Failure": self = .knownIssue
        case "Failed": self = .issue
        case "Runtime Warning": self = .runtimeWarning
        case "Warning": self = .warning
        default: return nil
        }
    }
}

extension Markdown.Diagnostic.Level {
    public static let error = Self(
        icon: .error,
        iconColor: .text.error,
        highlightColor: .background.muted.error,
        underlineColor: .border.error,
        backgroundColor: .background.error,
        detailBackgroundColor: .background.muted.error,
        buttonBackgroundColor: .background.tertiary
    )

    public static let issue = Self(
        icon: .failure,
        iconColor: .text.error,
        highlightColor: .background.muted.error,
        backgroundColor: .background.error,
        detailBackgroundColor: .background.muted.error,
        buttonBackgroundColor: .background.tertiary
    )

    public static let knownIssue = Self(
        icon: .failure,
        iconColor: .gray,
        highlightColor: .background.tertiary,
        backgroundColor: .background.neutral,
        detailBackgroundColor: .background.tertiary,
        buttonBackgroundColor: .background.secondary
    )

    public static let runtimeWarning = Self(
        icon: .warning,
        iconColor: .purple,
        highlightColor: .background.muted.info,
        backgroundColor: .background.info,
        detailBackgroundColor: .background.muted.info,
        buttonBackgroundColor: .background.tertiary
    )

    public static let warning = Self(
        icon: .warning,
        iconColor: .yellow,
        highlightColor: .background.muted.warning,
        underlineColor: .border.warning,
        backgroundColor: .background.warning,
        detailBackgroundColor: .background.muted.warning,
        buttonBackgroundColor: .background.tertiary
    )
}
