import RaptorCore
import RaptorResources
import Testing

struct ResourceModuleTests {
    @Test func themeAndAssetsWithoutPublishing() async throws {
        let css = await RaptorAssets.themeCSS(for: CoreModuleTests.Host())
        #expect(!css.isEmpty)
        let url = try #require(RaptorAssets.bundle.url(
            forResource: "RaptorAssets/js/raptor-color-scheming",
            withExtension: "js"
        ))
        #expect(try !Data(contentsOf: url).isEmpty)
    }
}
