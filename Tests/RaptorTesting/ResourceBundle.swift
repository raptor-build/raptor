import Foundation
import Testing

@testable import Raptor

@Suite("Resource bundle")
struct ResourceBundleTests {
    @Test("Bundled files remain available outside the reserved Resources directory")
    func resourcePaths() throws {
        let root = try #require(bundle.resourceURL)
        let assets = root.appending(path: "RaptorAssets")
        for path in ["js/raptor-color-scheming.js", "js/prism/prism-core.js", "css/prism", "css/raptor-core", "fonts/bootstrap-icons.woff2"] {
            #expect(FileManager.default.fileExists(atPath: assets.appending(path: path).path))
        }
    }
}
