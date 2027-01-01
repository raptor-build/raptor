/// A host-managed document with no implicit metadata, styles or scripts.
/// A nil head renders just the body content for partial page updates.
public struct EmbeddedDocument<Header: HTML, Content: HTML>: Document {
    private let head: Header?
    private let content: Content

    public init(head: Header?, @HTMLBuilder body: () -> Content) {
        self.head = head
        self.content = body()
    }

    public init(@HTMLBuilder head: () -> Header, @HTMLBuilder body: () -> Content) {
        self.init(head: head(), body: body)
    }

    public init(@HTMLBuilder fragment: () -> Content) where Header == EmptyHTML {
        self.init(head: nil, body: fragment)
    }

    public func render() -> Markup {
        guard let head else { return content.render() }
        return Group {
            "<!doctype html>"
            Tag("html") {
                Tag("head") { head }
                Tag("body") { content }
            }
        }.render()
    }
}
