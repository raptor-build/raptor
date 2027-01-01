import RaptorMarkdown
import Testing

@Test func standaloneMarkdown() {
    let text = Text(markdown: "**Hello**")
    #expect(text.render().string.contains("<strong>Hello</strong>"))
}
