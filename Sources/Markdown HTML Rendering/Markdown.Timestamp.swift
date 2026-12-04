extension Markdown {
    public struct Timestamp: WHATWG.HTML.View {
        public var hour: Int
        public var minute: Int
        public var second: Int
        public var speaker: String?

        public init?(format: String, speaker: String?) {
            let components = format.split(separator: ":")
            guard let second = components.last.flatMap({ Int($0) }) else { return nil }
            self.hour = components.dropLast(2).last.flatMap { Int($0) } ?? 0
            self.minute = components.dropLast().last.flatMap { Int($0) } ?? 0
            self.second = second
            self.speaker = speaker
        }
    }
}

/// The timestamp of a transcript, before it moved under ``Markdown``.
@available(*, deprecated, renamed: "Markdown.Timestamp")
public typealias Timestamp = Markdown.Timestamp

extension Markdown.Timestamp {
    public var duration: Int {
        hour * 60 * 60 + minute * 60 + second
    }

    public var id: String {
        "t\(duration)"
    }

    public var anchor: String {
        "#\(id)"
    }

    public func formatted() -> String {
        var formatted = hour > 0 ? "\(hour):" : ""
        formatted.append("\(hour > 0 && minute < 10 ? "0" : "")\(minute):")
        formatted.append("\(second < 10 ? "0" : "")\(second)")
        return formatted
    }

    public var body: some WHATWG.HTML.View {
        WHATWG.HTML.ContentDivision.Element {
            if let speaker {
                WHATWG.HTML.StrongImportance.Element {
                    WHATWG.HTML.Text(speaker)
                }
                .css
                .color(DarkModeColor.gray500)
                .fontSize(W3C.CSS.FontSize.rem(0.875))
                .inlineStyle("text-transform", "uppercase")
                .desktop {
                    $0.lineHeight(1)
                        .position(.relative)
                        .top(W3C.CSS.Top.rem(0.5))
                }
            }

            let duration = self.duration
            WHATWG.HTML.ContentDivision.Element {
                WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.Anchor.Element(href: .init(value: anchor)) {
                        WHATWG.HTML.Text(formatted())
                    }
                    .attribute("data-timestamp", "\(duration)")
                    .css
                    .color(DarkModeColor.gray800.withDarkColor(.gray300))
                }
                .id(id)
                .css
                .fontSize(W3C.CSS.FontSize.small)
                .textDecoration(W3C.CSS.TextDecoration.none)
                .inlineStyle("font-variant-numeric", "tabular-nums")
                .desktop {
                    $0.marginLeft(W3C.CSS.MarginLeft.rem(-4))
                        .lineHeight(3)
                        .position(.absolute)
                        .textAlign(.right)
                        .width(W3C.CSS.Width.rem(3.25))
                }
            }
        }
        .css
        .mobile {
            $0.display(W3C.CSS.Display.flex)
                .flexDirection(W3C.CSS.FlexDirection.columnReverse)
                .rowGap(W3C.CSS.RowGap.length(.rem(0.5)))
        }
    }
}
