import RaptorCore

extension Post {
    /// Keys for resources required on initialization
    static nonisolated let resourceKeys: [URLResourceKey] = [.creationDateKey, .contentModificationDateKey]

    /// Creates a new `Post` instance by parsing Markdown from a filesystem URL.
    /// - Parameters:
    ///   - url: The filesystem URL containing the Markdown source to parse.
    ///   - resourceValues: Resource values providing creation and last-modified dates
    ///     for the content.
    ///   - deployPath: An optional URL path used when publishing this content.
    ///     If omitted, the path is resolved from front-matter metadata or inferred
    ///     from the content’s location in the source directory.
    ///   - defaultLocale: The site’s default locale, if any. This is used to
    ///     correctly infer content type paths when the site is multilingual,
    ///     ensuring that locales aren't mistaken for type folders.
    ///   - sourcesDirectory: The root's Sources directory used to resolve relative include
    ///     paths when expanding `@{text:...}` and `@{code:...}` tokens.
    ///   - processor: The post processor responsible for transforming Markdown into
    ///     renderable components.
    ///   - widgets: A collection of `PostWidget` values that may be injected into the
    ///     Markdown using widget tokens (for example, `@{MyWidget}`).
    /// - Throws: A `PublishingError` if the file cannot be read or if processing fails.
    init(
        from url: URL,
        resourceValues: URLResourceValues,
        deployPath: String,
        defaultLocale: Locale?,
        sourcesDirectory: URL,
        processor: any PostProcessor,
        widgets: [any PostWidget]
    ) throws {
        self.init()
        var markdown: String

        do {
            markdown = try String(contentsOf: url, encoding: .utf8)
        } catch {
            throw BuildError.unopenableFile(error.localizedDescription)
        }

        markdown = processMetadata(for: markdown)

        let (unescaped, escapedTokens) = extractEscapedTokens(from: markdown)
        markdown = unescaped

        markdown = injectCodeIncludes(from: sourcesDirectory, into: markdown)
        markdown = injectTextIncludes(from: sourcesDirectory, into: markdown)
        markdown = injectPostWidgets(from: widgets, into: markdown, processor: processor)

        markdown = restoreEscapedTokens(in: markdown, tokens: escapedTokens)

        var processor = processor
        let components = try processor.process(markdown)
        self.text = PostText(components.body)
        self.description = metadata["description"] as? String ??
            components.description.strippingTags()

        resolveTitle(components.title, url: url)
        populateMetadataDates(urlValues: resourceValues)

        self.rawPath = metadata["path"] as? String ?? deployPath

        // Save the first subfolder in the path as the post's type
        let pathParts = rawPath.split(separator: "/").map(String.init)
        let typeIndex = (locale != defaultLocale && pathParts.first == locale.asRFC5646) ? 1 : 0

        if pathParts.count > typeIndex + 1 {
            metadata["type"] = pathParts[typeIndex]
        }

        syntaxHighlighters = processor.syntaxHighlighterLanguages
    }

    /// Determines the post title using metadata, parsed content, or the URL filename.
    /// Prioritizes title from metadata, falls back to parsed title, and uses filename as last resort.
    /// - Parameters:
    ///   - title: The title from the parsed content
    ///   - url: The URL of the source file, used as fallback for the title
    private mutating func resolveTitle(_ title: String, url: URL) {
        if let title = metadata["title"] as? String {
            self.title = title
        } else if title.isEmpty {
            // Assign a title that's better than the default empty string.
            self.title = url.deletingPathExtension().lastPathComponent
        } else {
            self.title = title.strippingTags()
        }
    }

    /// Looks for and parses any YAML front matter from this Markdown.
    /// - Parameter markdown: The Markdown string to process.
    /// - Returns: The remaining Markdown, once front matter has been removed.
    private mutating func processMetadata(for markdown: String) -> String {
        if markdown.starts(with: "---") {
            let parts = markdown.split(separator: "---", maxSplits: 1, omittingEmptySubsequences: true)

            let header = parts[0].split(separator: "\n", omittingEmptySubsequences: true)

            for entry in header {
                let entryParts = entry.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: true)
                guard entryParts.count == 2 else { continue }

                let trimmedValue = entryParts[1].trimmingCharacters(in: .whitespaces)
                metadata[entryParts[0].trimmingCharacters(in: .whitespaces)] = trimmedValue
            }

            return String(parts[1].trimmingCharacters(in: .whitespacesAndNewlines))
        } else {
            return markdown
        }
    }

    /// Populates the post's metadata with publication and modification dates.
    /// Uses filesystem dates when metadata dates are unavailable or invalid.
    /// - Parameter urlValues: Resource values containing filesystem creation and modification dates
    private mutating func populateMetadataDates(urlValues: URLResourceValues) {
        if let date = parseMetadataDate(for: "date") {
            metadata["date"] = date
        } else {
            metadata["date"] = urlValues.creationDate ?? Date.now
            hasAutomaticDate = true
        }

        if let lastModified = parseMetadataDate(for: "modified", "lastModified") {
            metadata["lastModified"] = lastModified
        } else {
            metadata["lastModified"] = urlValues.contentModificationDate ?? Date.now
        }
    }

    /// Attempts to parse a date string in the format "y-M-d HH:mm" or "y-M-d".
    /// - Parameter date: The date string to parse
    /// - Returns: A `Date` if parsing succeeds, `nil` otherwise
    private func process(date: String) -> Date? {
        let formatter = DateFormatter()
        formatter.timeZone = .gmt

        let formats = ["y-M-d", "y-M-d HH:mm", "y-M-d H:m", "y-M-d HH:mm:ss", "y-M-d H:m:s"]
        for format in formats {
            formatter.dateFormat = format
            if let date = formatter.date(from: date) {
                return date
            }
        }

        return nil
    }

    /// Extracts and parses a date from metadata using specified identifiers.
    /// - Parameter ids: The metadata keys to check for date values
    /// - Returns: A parsed `Date` if found, `nil` otherwise
    /// - Throws: An error if date parsing fails
    private func parseMetadataDate(for ids: String...) -> Date? {
        for id in ids {
            guard let dateString = metadata[id] as? String else { continue }
            if let date = process(date: dateString) {
                return date
            } else {
                BuildContext.logError(.badContentDateFormat)
                continue
            }
        }

        return nil
    }
}
