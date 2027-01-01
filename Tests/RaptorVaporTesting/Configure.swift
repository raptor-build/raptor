import Testing
@testable import RaptorVapor

@Suite("Host-managed rendering")
struct ConfigureTests {
    private struct Home: Page {
        var title = "Home"
        var body: some HTML { "Hello from the host" }
    }

    private struct HostSite: Site {
        var name = "Before prepare"
        let url = URL(static: "https://example.org")
        let layout = EmptyLayout()
        var homePage = Home()
        let prettifyHTML = false

        mutating func prepare() async throws {
            homePage.title = "Prepared"
        }
    }

    @Test func configureWithoutMounting() async throws {
        let app = try await Application.make(.testing)
        do {
            let routes = app.routes.all.count
            let middleware = app.middleware.resolve().count
            let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
            try await app.configure(HostSite(), rootDirectory: root)
            #expect(app.site.homePage.title == "Prepared")
            #expect(app.site.rootDirectory == root)
            #expect(app.site.posts.isEmpty)
            #expect(app.routes.all.count == routes)
            #expect(app.middleware.resolve().count == middleware)
            let request = Request(application: app, on: app.eventLoopGroup.next())
            let response = try request.render(Home())
            #expect(response.status == .ok)
            #expect(response.body.string?.contains("Hello from the host") == true)
            #expect(!FileManager.default.fileExists(atPath: root.path))
        } catch {
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }
}
