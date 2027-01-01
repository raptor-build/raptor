//
//  Tag.swift
//  Raptor
//  https://raptor.build
//  See LICENSE for license information.
//

import Foundation
import Testing

@testable import Raptor

/// Tests for the `Tag` element.
@Suite("Tag Tests")
struct TagTests {
    @Test("Void head elements omit end tags and empty scripts stay paired")
    func documentHead() {
        #expect(Tag("meta").attribute("charset", "utf-8").markupString() == #"<meta charset="utf-8">"#)
        #expect(Tag("link").markupString() == "<link>")
        #expect(Tag("script").markupString() == "<script></script>")
    }

    @Test("Void elements", arguments: [
        "area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr", "BR"
    ])
    func voidElement(name: String) {
        #expect(Tag(name).markupString() == "<\(name)>")
    }

    @Test("Basic Tag", arguments: ["tag_1", "tag_2", "tag_3"])
    func basicTag(tagName: String) {
        // Given
        let element = Tag(tagName)
        // When
        let output = element.markupString()

        // Then
        #expect(output == "<\(tagName)></\(tagName)>")
    }

    @Test("Tag with single element", arguments: ["tag_1", "tag_2", "tag_3"])
    func tagWithSingleElement(tagName: String) {
        // Given
        let htmlElement = InlineText("Test Span")
        let element = Tag(tagName) { htmlElement }

        // When
        let output = element.markupString()

        // Then
        #expect(output == "<\(tagName)><span>Test Span</span></\(tagName)>")
    }

    @Test("Tag with multiple elements", arguments: ["tag_1", "tag_2", "tag_3"])
    func tagWithMultipleElements(tagName: String) {
        // Given
        let element = Tag(tagName) {
            InlineText("Test Span 1")
            InlineText("Test Span 2")
        }

        // When
        let output = element.markupString()

        // Then
        #expect(output == "<\(tagName)><span>Test Span 1</span><span>Test Span 2</span></\(tagName)>")
    }
}
