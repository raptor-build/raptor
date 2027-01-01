@_exported import RaptorCore
@_exported import RaptorFormatting
@_exported import RaptorMarkdown
@_exported import RaptorResources

/// A site with content discovery, standard assets and static publishing.
public protocol PublishingSite: RenderableSite {
    /// The post processor to use for each `PostPage`.
    associatedtype PostProcessorType: PostProcessor

    /// The post processor to use for content in this site. Note: This
    /// only applies to content pages rendered from the Content folder;
    /// the standard MarkdownToHTML parser is used for `Text` and
    /// other built-in elements regardless of the setting here.
    var postProcessor: PostProcessorType { get }
}

public extension PublishingSite {
    nonisolated var raptorAssets: Bundle? { RaptorAssets.bundle }
    nonisolated var htmlFormatter: (@Sendable (String) throws -> String)? { HTMLFormatter.prettyPrint }

    /// Use the standard `MarkdownToHTML` processor by default.
    var postProcessor: MarkdownToHTML { .init() }

    /// Performs the entire publishing flow from a file in user space, e.g. main.swift
    /// or Site.swift.
    /// - Parameters:
    ///   - file: The path of the file that triggered the build. This is used to
    ///   locate the base directory for their project, so we can find
    ///   key folders.
    ///   - buildDirectoryPath: This path will generate the necessary
    ///   artifacts for the web page. Please modify as needed.
    ///   The default is "Build".
    mutating func publish(
        from file: StaticString = #filePath,
        buildDirectoryPath: String = "Build"
    ) async throws {
        let context = try await preparePublishingContext(
            from: file,
            buildDirectoryPath: buildDirectoryPath)

        var publisher = try SitePublisher(
            for: self,
            with: context.content,
            buildContext: context.buildContext,
            rootDirectory: context.rootDirectory,
            buildDirectory: context.buildDirectory)

        try await publisher.publish()
    }
}

package extension PublishingSite {
    /// Prepares the site for rendering by loading content, resolving environments,
    /// and executing site-level preparation.
    ///
    /// This method performs all shared setup required by both publishing and
    /// development servers, including content loading, environment construction,
    /// localization registration, and build context resolution.
    ///
    /// - Parameters:
    ///   - file: The source file that initiated the build. Used to locate the site root.
    ///   - buildDirectoryPath: The relative path where build artifacts should be written.
    /// - Returns: A fully prepared build state ready for rendering or publishing.
    mutating func preparePublishingContext(
        from file: StaticString = #filePath,
        buildDirectoryPath: String = "Build"
    ) async throws -> PublishingContext {
        let packageDirectory = try URL.packageDirectory(from: file)
        let rootDirectory = packageDirectory
        let buildDirectory = packageDirectory.appending(path: buildDirectoryPath)

        let contentLoader = ContentLoader(
            processor: postProcessor,
            locales: locales,
            widgets: postWidgets)

        var environment = EnvironmentValues(
            rootDirectory: rootDirectory,
            site: self.context,
            allContent: [])

        var renderingContext = RenderingContext(
            site: context,
            posts: [],
            rootDirectory: rootDirectory,
            buildDirectory: buildDirectory,
            environment: environment)

        let (allContent, postContext) = try BuildContext.withNewContext {
            try RenderingContext.$current.withValue(renderingContext) {
                try contentLoader.load(from: rootDirectory)
            }
        }

        environment.posts = PostCollection(content: allContent)
        renderingContext.posts = allContent
        renderingContext.environment = environment

        if isMultilingual {
            Localizer.autoRegister(from: file)
        }

        var (_, buildContext) = try await BuildContext.withNewContext {
            try await RenderingContext.$current.withValue(renderingContext) {
                try await prepare()
            }
        }

        buildContext = buildContext.merging(postContext)
        buildContext.syntaxHighlighterLanguages = OrderedSet(allContent.flatMap(\.syntaxHighlighters))

        return PublishingContext(
            content: allContent,
            buildContext: buildContext,
            rootDirectory: rootDirectory,
            buildDirectory: buildDirectory)
    }
}
