import RaptorCore
import Testing

struct CoreModuleTests {
    struct Home: Page {
        let title = "Home"
        var body: some HTML { Tag("p") { "Host content" } }
    }

    struct Host: RenderableSite {
        let name = "Example"
        let url = URL(static: "https://example.org")
        let layout = EmptyLayout()
        let homePage = Home()
    }

    @Test func hostOwnsAssetsAndFormatting() {
        let site = Host()
        #expect(site.raptorAssets == nil)
        #expect(site.htmlFormatter == nil)
        #expect(site.homePage.body.render().string == "<p>Host content</p>")
    }
}
