import RaptorFormatting
import Testing

@Test func standaloneFormatting() throws {
    let pretty = try HTMLFormatter.prettyPrint("<p>test</p>")
    #expect(pretty.contains("<p>test</p>"))
    #expect(pretty.contains("\n"))
}
