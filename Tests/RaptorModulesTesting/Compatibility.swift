import Raptor
import Testing

private struct HomePage: Raptor.Page {
    let title = "Home"
    var body: some HTML { Text(markdown: "Welcome") }
}

private struct ExampleSite: Raptor.Site {
    let name = "Example"
    let url = URL(static: "https://example.org")
    let layout = EmptyLayout()
    let homePage = HomePage()
}

@Test func originalImportKeepsPublishingDefaults() throws {
    let site = ExampleSite()
    let _: MarkdownToHTML = site.postProcessor
    let format = try #require(site.htmlFormatter)
    #expect(try format("<p>test</p>").contains("<p>test</p>"))
    #expect(site.raptorAssets == Raptor.bundle)
    #expect(!Raptor.version.isEmpty)
}
