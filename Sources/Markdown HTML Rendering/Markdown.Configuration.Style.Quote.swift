import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Configuration.Style {

    public struct Quote: Sendable {
        public var style:
            @Sendable (_ name: String) -> (
                backgroundColor: DarkModeColor, borderColor: DarkModeColor
            )

        public init(
            _ style:
                @escaping @Sendable (_ name: String) -> (
                    backgroundColor: DarkModeColor, borderColor: DarkModeColor
                )
        ) {
            self.style = style
        }
    }
}

extension Markdown.Configuration.Style.Quote {
    public static var `default`: Self {
        .init { name in
            switch name {
            case "Warning", "Correction":
                return (backgroundColor: .background.warning, borderColor: .border.warning)

            case "Important":
                return (
                    backgroundColor: .background.highlighted, borderColor: .border.highlighted
                )

            case "Announcement", "Tip":
                return (backgroundColor: .background.info, borderColor: .border.info)

            default:
                return (backgroundColor: .background.neutral, borderColor: .border.neutral)
            }
        }
    }

    public func adding(
        _ name: String,
        backgroundColor: DarkModeColor,
        borderColor: DarkModeColor
    ) -> Self {
        Markdown.Configuration.Style.Quote { n in
            if n == name { return (backgroundColor: backgroundColor, borderColor: borderColor) }
            return self.style(n)
        }
    }
}

extension Markdown.Configuration.Style {
    @available(*, deprecated, renamed: "Markdown.Configuration.Style.Quote")
    public typealias BlockQuoteStyle = Markdown.Configuration.Style.Quote
}
