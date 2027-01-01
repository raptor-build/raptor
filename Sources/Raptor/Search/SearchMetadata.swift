//
// SearchMetadata.swift
// Raptor
// https://raptor.build
// See LICENSE for license information.
//

/// Metadata for a searchable document, containing its unique identifier,
/// title, description, and optional tags and date.
package struct SearchMetadata: Sendable {
    /// A unique identifier for the document.
    package var id: String

    /// The document's title.
    package var title: String

    /// A brief description of the document's contents.
    package var description: String

    /// Tags that categorize the document.
    package var tags: [String]?

    /// When the document was created or last modified.
    package var date: Date?

    package init(id: String, title: String, description: String, tags: [String]? = nil, date: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.tags = tags
        self.date = date
    }
}
