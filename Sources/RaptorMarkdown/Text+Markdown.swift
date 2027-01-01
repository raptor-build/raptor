@_exported import RaptorCore

public extension Text where Content == String {
    /// Parse Markdown without loading content from a site directory.
    init(markdown: String) {
        self.init(markup: markdown, processor: MarkdownToHTML())
    }
}
