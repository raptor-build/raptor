//
//  Attributes.swift
//  Raptor
//  https://raptor.build
//  See LICENSE for license information.
//

@testable import Raptor
import Testing

/// Tests for the element's `Attributes`.
@Suite("Attributes Tests")
struct AttributesTest {
    private static let tags: [String] = ["body", "btn", "img", "div", "nav", "section"]

    @Test("Classes are ordered", arguments: tags)
    func classes_areOrdered(tag: String) {
        let element = Tag(tag) {}.class("foo", "bar", "baz", "qux")
        let output = element.markupString()
        let expected = "<\(tag) class=\"foo bar baz qux\">\(expectedEndTag(for: tag))"
        #expect(output == expected)
    }

    @Test("Custom attributes are ordered", arguments: tags)
    func customAttributes_areOrdered(tag: String) {
        let element = Tag(tag) {}
            .customAttribute(name: "qux", value: "qux")
            .customAttribute(name: "baz", value: "baz")
            .customAttribute(name: "foo", value: "foo")
            .customAttribute(name: "bar", value: "bar")

        let output = element.markupString()
        #expect(output == "<\(tag) qux=\"qux\" baz=\"baz\" foo=\"foo\" bar=\"bar\">\(expectedEndTag(for: tag))")
    }

    @Test("Events are ordered", arguments: tags)
    func events_areOrdered(tag: String) {
        let element = Tag(tag) {}
            .onEvent(.mouseUp, [ShowAlert(message: "bar")])
            .onEvent(.mouseDown, [ShowAlert(message: "baz")])

        let output = element.markupString()

        #expect(output == """
        <\(tag) onmouseup=\"alert('bar')\" onmousedown=\"alert('baz')\">\(expectedEndTag(for: tag))
        """)
    }

    @Test("Styles are ordered", arguments: tags)
    func styles_areOrdered(tag: String) {
        let element = Tag(tag) {}
            .style(
                .zIndex(1),
                .color(.named("red")),
                .cursor(.pointer)
            )
        let output = element.markupString()
        #expect(output == "<\(tag) style=\"z-index: 1; color: red; cursor: pointer\">\(expectedEndTag(for: tag))")
    }

    @Test("Aria attributes are ordered", arguments: tags)
    func ariaAttributes_areOrdered(tag: String) {
        let element = Tag(tag) {}
            .aria(.atomic, "bar")
            .aria(.checked, "qux")
            .aria(.setSize, "foo")

        let output = element.markupString()
        #expect(output == "<\(tag) aria-atomic=\"bar\" aria-checked=\"qux\" aria-setsize=\"foo\">\(expectedEndTag(for: tag))")
    }

    @Test("Data attributes are ordered", arguments: tags)
    func dataAttributes_areOrdered(tag: String) {
        let element = Tag(tag) {}
            .data("foo", "bar")
            .data("baz", "qux")
            .data("qux", "foo")
            .data("bar", "baz")

        let output = element.markupString()
        #expect(output == "<\(tag) data-foo=\"bar\" data-baz=\"qux\" data-qux=\"foo\" data-bar=\"baz\">\(expectedEndTag(for: tag))")
    }

    @Test("Boolean attributes are ordered", arguments: tags)
    func booleanAttributes_areOrdered(tag: String) {
        let element = Tag(tag) {}
            .customAttribute(.disabled)
            .customAttribute(.required)
            .customAttribute(.selected)

        let output = element.markupString()
        #expect(output == "<\(tag) disabled required selected>\(expectedEndTag(for: tag))")
    }
}
