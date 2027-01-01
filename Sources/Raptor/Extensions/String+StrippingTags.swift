//
// String+StrippingTags.swift
// Raptor
// https://raptor.build
// See LICENSE for license information.
//

import Foundation

extension String {
    /// Removes all HTML tags from a string, so it's safe to use as plain-text.
    package func strippingTags() -> String {
        self.replacing(#/<.*?>/#, with: "")
    }
}
