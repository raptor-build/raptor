import Foundation

/// Native elements without layout regions, generated IDs or framework styles.
/// Builders accept markup like Tag. Use escaped(_:) for untrusted strings.
/// Named string parameters take plain values and are escaped internally.
public enum NativeHTML {
    public static func escaped(_ value: String) -> String {
        value.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }

    public static func main<Content: HTML>(@HTMLBuilder _ content: () -> Content) -> Tag<Content> {
        Tag("main", content: content)
    }

    public static func nav<Content: HTML>(@HTMLBuilder _ content: () -> Content) -> Tag<Content> {
        Tag("nav", content: content)
    }

    public static func aside<Content: HTML>(@HTMLBuilder _ content: () -> Content) -> Tag<Content> {
        Tag("aside", content: content)
    }

    public static func dialog<Content: HTML>(@HTMLBuilder _ content: () -> Content) -> Tag<Content> {
        Tag("dialog", content: content)
    }

    public static func details<Content: HTML>(@HTMLBuilder _ content: () -> Content) -> Tag<Content> {
        Tag("details", content: content)
    }

    public static func summary<Content: HTML>(@HTMLBuilder _ content: () -> Content) -> Tag<Content> {
        Tag("summary", content: content)
    }

    public static func progress() -> Tag<EmptyHTML> {
        Tag("progress")
    }

    public static func label<Content: HTML>(
        for controlID: String? = nil, @HTMLBuilder _ content: () -> Content
    ) -> Tag<Content> {
        var label = Tag("label", content: content)
        if let controlID {
            label.attributes.append(customAttributes: .init(name: "for", value: escaped(controlID)))
        }
        return label
    }

    public enum Selection: Sendable {
        case file, files, directory
    }

    public static func filePicker(_ selection: Selection) -> some InlineContent {
        var input = Input()
        input.attributes.append(customAttributes: .init(name: "type", value: "file"))
        if selection != .file {
            input.attributes.append(customAttributes: .init("multiple"))
        }
        if selection == .directory {
            input.attributes.append(customAttributes: .init("webkitdirectory"), .init("directory"))
        }
        return input
    }
}
