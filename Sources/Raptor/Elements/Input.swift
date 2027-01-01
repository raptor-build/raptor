//
// Input.swift
// Raptor
// https://raptor.build
// See LICENSE for license information.
//

/// An input element for use in form controls.
public struct Input: InlineContent {
    public enum Kind: String {
        case checkbox, file, text
    }

    // TextField supplies its own attributes, including the input type.
    init() {}

    /// A native field without a form wrapper, for externally controlled inputs.
    public init(_ kind: Kind) {
        attributes.append(customAttributes: .init(name: "type", value: kind.rawValue))
    }

    /// The content and behavior of this HTML.
    public var body: Never { fatalError() }

    /// The standard set of control attributes for HTML elements.
    public var attributes = CoreAttributes()

    public func render() -> Markup {
        Markup("<input\(attributes) />")
    }
}
