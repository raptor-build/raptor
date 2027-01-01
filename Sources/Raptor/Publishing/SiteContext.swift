//
// SiteContext.swift
// Raptor
// https://raptor.build
// See LICENSE for license information.
//

/// Defines all static configuration for a site as declared by the user.
package struct SiteContext: Sendable {
    /// The display name of the site.
    package let name: String

    /// A suffix automatically appended to page titles.
    let titleSuffix: String

    /// A short descriptive summary of the site.
    package let description: String?

    /// The root URL where the site will be hosted.
    package let url: URL

    /// Configuration for generating RSS/Atom feeds.
    package let feedConfiguration: FeedConfiguration?

    /// All locales supported by the site.
    package let locales: [Locale]

    /// A version identifier used for cache-busting static assets.
    let version: String

    /// All visual themes available to the site.
    package let themes: [any Theme]

    /// The default author used for generated pages and posts.
    package let author: String

    /// The URL of the favicon used for the site.
    let favicon: URL?

    /// Indicates whether built-in search support is enabled.
    package let isSearchEnabled: Bool

    /// Indicates whether the site supports multiple languages.
    package let isMultilingual: Bool

    /// Global configuration for syntax highlighting behavior.
    package let syntaxHighlighterConfiguration: SyntaxHighlighterConfiguration

    /// The preferred global color scheme for the site.
    let colorScheme: SiteColorScheme

    /// Themes used for syntax highlighting across the site.
    let highlighterThemes: [any SyntaxHighlighterTheme]

    /// Configuration for generating the site's robots.txt file.
    package let robotsConfiguration: RobotsConfiguration

    let raptorAssets: Bundle?
    let prettifyHTML: (@Sendable (String) throws -> String)?

    /// The first locale in the site's locale list, used as the default.
    package var defaultLocale: Locale? {
        locales.first
    }
}
