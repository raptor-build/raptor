import Testing
@testable import Raptor

@Suite("Host-managed documents")
struct EmbeddedDocumentTests {
    @Test func explicitHead() {
        withTestRenderingEnvironment {
            let document = EmbeddedDocument {
                Tag("title") { "Example" }
            } body: {
                Tag("main") { "Hello" }
            }
            #expect(document.render().string == """
            <!doctype html><html><head><title>Example</title></head><body><main>Hello</main></body></html>
            """)
        }
    }

    @Test func fragment() {
        withTestRenderingEnvironment {
            let fragment = EmbeddedDocument(fragment: { Tag("main") { "Hello" } })
            #expect(fragment.render().string == "<main>Hello</main>")
        }
    }
}
