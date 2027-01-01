//
// Post.swift
// Raptor
// https://raptor.build
// See LICENSE for license information.
//

import Foundation

/// One piece of Markdown content for this site.
///
/// - Important: If your content has code blocks containing angle brackets (`<`...`>`),
/// such as Swift generics, the prettifier will interpret these as HTML tags and break
/// the code's formatting. To avoid this issue, either set your site’s `shouldPrettify`
/// property to `false`, or replace `<` and `>` with their character entity references,
/// `&lt;` and `&gt;` respectively.
public struct Post: Sendable {
    /// The visual style for tag links.
    public enum TagLinkStyle: Hashable, CaseIterable, Sendable {
        /// Displays tags as badge components with primary role and margin.
        case automatic
        /// Displays tags as simple text links.
        case plain
    }

    /// The main title for this content.
    public var title: String = ""

    /// A summary of this content.
    public var description: String = ""

    /// A localized path for this content.
    public var path: String = ""

    /// Extra metadata as extracted from YAML front matter.
    /// See https://jekyllrb.com/docs/front-matter/
    public var metadata: [String: any Sendable] = [:]

    /// The main text of this content. Excludes its title.
    public var text: PostText = .init()

    /// Set to true when no specific date was found for this content,
    /// so one was provided by examining the filesystem date.
    public var hasAutomaticDate = false

    /// The publication date of this content.
    public var date: Date {
        metadata["date"] as? Date ?? .now
    }

    /// The last modified date of this content. This might be the same as
    /// the publication date if the content has not subsequently been changed.
    public var lastModified: Date {
        metadata["lastModified"] as? Date ?? date
    }

    /// The `ContentLayout` name to use for this content. This should be the name
    /// of a type that conforms to the `ContentLayout` protocol.
    public var layout: String? {
        metadata["layout"] as? String
    }

    /// The type of this content. This is automatically provided by Raptor based
    /// on the first subdirectory of your Markdown file. For example, a file placed
    /// in Content/stories will have the type "stories".
    public var type: String {
        if let type = metadata["type"] {
            type as? String ?? ""
        } else {
            fatalError("""
            Unable to retrieve type for post '\(title)'. \
            Please file a bug report on the Raptor project.
            """)
        }
    }

    /// An array of the tags used to describe this content.
    public var tags: [TagMetadata]? {
        guard let tags = metadata["tags"] as? String else { return nil }

        return tags.splitAndTrim().map { tag in
            let tagPath = tag.convertedToSlug()
            return .init(name: tag, path: "/tags/\(tagPath)")
        }
    }

    /// The author for this content, if set.
    public var author: String? {
        metadata["author"] as? String
    }

    /// The subtitle for this content, if set.
    public var subtitle: String? {
        metadata["subtitle"] as? String
    }

    /// The image for this content, if set. This should be specified relative to
    /// the root of your site, e.g. /images/dog.jpg.
    public var image: String? {
        metadata["image"] as? String
    }

    /// An accessibility description for the image.
    public var imageDescription: String {
        metadata["alt"] as? String
            ?? ""
    }

    /// Whether this content should be published on the site or not. Defaults to true.
    public var isPublished: Bool {
        if let published = metadata["published"] as? String {
            Bool(published) ?? true
        } else {
            true
        }
    }

    /// A rough estimate of the number of words in this content.
    public var estimatedWordCount: Int {
        text.content.matches(of: #/[\w-]+/#).count
    }

    /// A rough estimate of how many minutes it takes to read this content,
    /// using an approximate value of 250 words per minute.
    public var estimatedReadingMinutes: Int {
        Int(ceil(Double(estimatedWordCount) / 250))
    }

    /// The syntax highlighters used by this post.
    package var syntaxHighlighters = Set<SyntaxHighlighterLanguage>()

    /// The locale this post belongs to (e.g. `en-US`, `fr`, etc.).
    /// Automatically inferred from the file path or metadata.
    package var locale: Locale = .automatic

    /// The raw path for this content.
    package var rawPath: String = ""

    /// A normalized, locale-independent relative path.
    package var relativePath: String {
        rawPath.trimmingCharacters(in: .init(charactersIn: "/"))
    }

    package init() {}

    /// Returns the canonical, locale-aware absolute URL for this post.
    /// Example: https://example.com/it/my-post
    public func absoluteURL(in site: any RenderableSite) -> String {
        var url = site.url
        let isDefaultLocale = site.defaultLocale == locale
        if site.isMultilingual, !isDefaultLocale {
            url.appendPathComponent(locale.asRFC5646)
        }
        url.appendPathComponent(relativePath)
        return url.absoluteString
    }

    /// Returns the canonical, locale-aware absolute URL for this post.
    /// Example: https://example.com/it/my-post
    package func absoluteURL(in site: SiteContext) -> String {
        var url = site.url
        let isDefaultLocale = site.defaultLocale == locale
        if site.isMultilingual, !isDefaultLocale {
            url.appendPathComponent(locale.asRFC5646)
        }
        url.appendPathComponent(relativePath)
        return url.absoluteString
    }

    /// Creates a view that features a post's tags
    /// - Parameter style: The visual style to use for the tag links. Defaults to `.automatic`
    /// - Returns: An array of `Link` objects for each tag, or `nil` if the post has no tags
    @HTMLBuilder public func tagLinks(style: TagLinkStyle = .automatic) -> some HTML {
        if let tags {
            ForEach(tags) { tag in
                if style == .automatic {
                    Link(destination: tag.path) {
                        Badge(tag.name)
                    }
                    .relationship(.tag)
                } else {
                    Link(tag.name, destination: tag.path)
                        .relationship(.tag)
                }
            }
        } else {
            EmptyInlineContent()
        }
    }
}
