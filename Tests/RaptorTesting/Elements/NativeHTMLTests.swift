import Testing
@testable import Raptor

@Suite("Embedded HTML")
struct NativeHTMLTests {
    @Test func nativeElements() {
        withTestRenderingEnvironment {
            let fragment = NativeHTML.main {
                NativeHTML.nav {
                    NativeHTML.details {
                        NativeHTML.summary { NativeHTML.escaped("A < B & C") }
                        NativeHTML.aside { "Content" }
                    }
                }
                NativeHTML.dialog { NativeHTML.progress().id("bar") }
            }
            #expect(fragment.render().string == """
            <main><nav><details><summary>A &lt; B &amp; C</summary><aside>Content</aside></details></nav><dialog><progress id="bar"></progress></dialog></main>
            """)
        }
    }

    @Test func fileControls() {
        withTestRenderingEnvironment {
            let single = NativeHTML.filePicker(.file).render().string
            let files = NativeHTML.filePicker(.files).render().string
            let directory = NativeHTML.filePicker(.directory).render().string
            #expect(single.contains("type=\"file\""))
            #expect(!single.contains("multiple"))
            #expect(files.contains("multiple"))
            #expect(!files.contains("directory"))
            #expect(directory.contains("multiple"))
            #expect(directory.contains(" webkitdirectory"))
            #expect(directory.contains(" directory"))
            let label = NativeHTML.label(for: "a\"b") { "Pick" }
            #expect(label.render().string == "<label for=\"a&quot;b\">Pick</label>")
        }
    }
}
