import SwiftSoup

/// HTML formatting for generated output. Parsing can change the original markup.
public enum HTMLFormatter {
    /// Reformat a document with two spaces of indentation per level.
    public static func prettyPrint(_ html: String) throws -> String {
        let doc = try SwiftSoup.parse(html)
        doc.outputSettings()
            .prettyPrint(pretty: true)
            .indentAmount(indentAmount: 2)
        return try doc.outerHtml()
    }
}
