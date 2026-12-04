import CSS_HTML_Rendering
import CSS_Theming
import HTML_Rendering

extension Markdown.Configuration.Style {

    public struct BlockQuoteStyle: Sendable {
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

extension Markdown.Configuration.Style.BlockQuoteStyle {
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
        Markdown.Configuration.Style.BlockQuoteStyle { n in
            if n == name { return (backgroundColor: backgroundColor, borderColor: borderColor) }
            return self.style(n)
        }
    }
}
