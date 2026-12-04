extension Markdown.Diagnostic.Icon {
    /// The kind of icon that a diagnostic shows.
    public enum Kind: Sendable {
        case error
        case failure
        case warning
    }
}
