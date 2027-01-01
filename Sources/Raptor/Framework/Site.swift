//
// Site.swift
// Raptor
// https://raptor.build
// See LICENSE for license information.
//

import Foundation

/// A protocol that defines the configuration and structure of a Raptor website.
///
/// The `RenderableSite` protocol is the core configuration point for your Raptor website. It defines
/// everything from basic metadata like the site's name and author, to the layout structure,
/// theming, and content organization.
///
/// To create a site, create a type that conforms to this protocol and implement the required
/// properties. Many properties have default implementations that provide common functionality,
/// which you can override as needed.
///
/// ```swift
/// struct MySite: RenderableSite {
///     var name = "My Awesome Site"
///     var url = URL(string: "https://example.com")!
///     var homePage = HomeView()
///     var layout = MainLayout()
///     var darkTheme: (any Theme)? = nil
/// }
/// ```
///
/// - Important: When implementing optional properties like `lightTheme` and `darkTheme`,
///   ensure the return type exactly matches the protocol requirement, e.g., `(any Theme)?`.
///   Swift's type system requires this exact match.
public protocol RenderableSite {
    /// The type of your homepage. Required.
    associatedtype HomePageType: Page

    /// The type used to generate your category pages. A default is provided that means
    /// no category pages are generated.
    associatedtype CategoryPageType: CategoryPage

    /// The type of your custom error page. No custom error page is provided by default.
    associatedtype ErrorPageType: ErrorPage

    /// The type of your custom search page. No custom search page is provided by default.
    associatedtype SearchPageType: SearchPage

    /// The type that defines the base layout structure for all pages.
    associatedtype LayoutType: Layout

    /// A robots.txt configuration for your site. A default is provided that means
    /// all robots can index all pages.
    associatedtype RobotsType: RobotsConfiguration

    /// The color scheme used by the site.
    typealias Scheme = SiteColorScheme

    /// The author of your site, which should be your name.
    /// Defaults to an empty string.
    nonisolated var author: String { get }

    /// A string to append to the end of your page titles. For example, if you have
    /// a page titled "About Me" and a site title suffix of " – My Awesome Site", then
    /// your rendered page title will be "About Me – My Awesome Site".
    /// Defaults to an empty string.
    nonisolated var titleSuffix: String { get }

    /// The name of your site. Required.
    nonisolated var name: String { get }

    /// An optional description for your site. Defaults to nil.
    nonisolated var description: String? { get }

    /// The language your site is published in. Defaults to `.en`.
    nonisolated var locales: [Locale] { get }

    /// The base URL for your site, e.g. https://www.example.com
    nonisolated var url: URL { get }

    /// A version identifier used for cache-busting static assets.
    nonisolated var version: String { get }

    /// Controls how the RSS feed for your site should be generated. The default
    /// configuration sends back content description only for 20 items. To disable
    /// your site's RSS feed, set this property to `nil`.
    nonisolated var feedConfiguration: FeedConfiguration? { get }

    /// Controls how search engines and similar index your site. The default
    /// configuration allows all robots to index everything.
    nonisolated var robotsConfiguration: RobotsType { get }

    /// The homepage for your site; what users land on when visiting your root domain.
    var homePage: HomePageType { get }

    /// An array of all the static pages you want to include in your site.
    @PageBuilder var pages: [any Page] { get }

    /// An array of all the post pages you want to include in your site.
    @PostPageBuilder var postPages: [any PostPage] { get }

    /// An array of `HTML` elements to inject into posts.
    @PostWidgetBuilder var postWidgets: [any PostWidget] { get }

    /// A type that conforms to `CategoryPage`, to be used when rendering individual
    /// category pages or the "all categories" page.
    var categoryPage: CategoryPageType { get }

    /// A type that conforms to `ErrorPage`, to be used when rendering status code errors.
    var errorPage: ErrorPageType { get }

    /// A type that conforms to `SearchPage`, to be used when show search results.
    var searchPage: SearchPageType { get }

    /// The base layout applied to all pages. This is used to render all pages that don't
    /// explicitly override the layout with something custom.
    var layout: LayoutType { get }

    /// The color scheme of the site.
    nonisolated var colorScheme: Scheme { get }

    /// The themes used by the website. The site defaults to the first theme in the array.
    @SiteThemeBuilder nonisolated var themes: [any Theme] { get }

    /// Controls how syntax highlighting behaves throughout your site. Languages used
    /// in Markdown files _must_ be included here. Languages specified in `CodeBlock`
    /// will be added automatically.
    nonisolated var syntaxHighlighterConfiguration: SyntaxHighlighterConfiguration { get }

    /// Standard asset bundle for sites that load the supplied styles and scripts.
    nonisolated var raptorAssets: Bundle? { get }

    /// Optional HTML formatter. A nil formatter preserves the original markup.
    nonisolated var htmlFormatter: (@Sendable (String) throws -> String)? { get }

    /// Controls whether HTML output should be formatted with proper indentation.
    ///
    /// - Important: If your site has code blocks containing angle brackets (`<`...`>`),
    /// such as Swift generics, the prettifier will interpret these as HTML tags
    /// and break the code's formatting. To avoid this issue, either set this property
    /// to `false` or replace `<` and `>` with their character entity references,
    /// `&lt;` and `&gt;` respectively.
    nonisolated var prettifyHTML: Bool { get }

    /// The path to the favicon
    nonisolated var favicon: URL? { get }

    /// The set of HTTP error types that this site can handle using its custom error page.
    @ErrorBuilder nonisolated var handledErrors: [any HTTPError] { get }

    /// Override this if you need to do custom work to your site before the build begins,
    /// such as downloading data, creating your staticPages array dynamically, etc.
    mutating func prepare() async throws
}

public extension RenderableSite {
    /// No default author.
    nonisolated var author: String { "" }

    /// No default title suffix.
    nonisolated var titleSuffix: String { "" }

    /// No default description.
    nonisolated var description: String? { nil }

    /// English as default locale.
    nonisolated var locales: [Locale] { [.automatic] }

    /// No version identifier by default.
    nonisolated var version: String { "" }

    /// Uses the default color scheme of the system.
    nonisolated var colorScheme: Scheme { .automatic }

    /// Uses the default light theme.
    nonisolated var themes: [any Theme] { [.default] }

    nonisolated var raptorAssets: Bundle? { nil }
    nonisolated var htmlFormatter: (@Sendable (String) throws -> String)? { nil }

    /// Use the configured formatter when one is available.
    nonisolated var prettifyHTML: Bool { true }

    /// No syntax highlighters by default.
    nonisolated var syntaxHighlighterConfiguration: SyntaxHighlighterConfiguration { .automatic }

    /// A default feed configuration allows 20 items of content, showing just
    /// their descriptions.
    nonisolated var feedConfiguration: FeedConfiguration? { .default }

    /// A default robots.txt configuration that allows all robots to index all pages.
    nonisolated var robotsConfiguration: DefaultRobotsConfiguration { DefaultRobotsConfiguration() }

    /// No static pages by default.
    var pages: [any Page] { [] }

    /// No post pages by default.
    var postPages: [any PostPage] { [] }

    /// No post widgets by default.
    var postWidgets: [any PostWidget] { [] }

    /// An empty tag page by default, which triggers no tag pages being generated.
    var categoryPage: EmptyCategoryPage { EmptyCategoryPage() }

    /// An empty error page by default, which triggers no error pages being generated.
    var errorPage: EmptyErrorPage { EmptyErrorPage() }

    /// An empty search page by default, which triggers no search page being generated.
    var searchPage: EmptySearchPage { EmptySearchPage() }

    /// The default favicon being nil
    nonisolated var favicon: URL? { nil }

    /// Defaults to handling only `PageNotFoundError`.
    nonisolated var handledErrors: [any HTTPError] { [PageNotFoundError()] }

    /// The default implementation does nothing.
    mutating func prepare() async throws {}
}
