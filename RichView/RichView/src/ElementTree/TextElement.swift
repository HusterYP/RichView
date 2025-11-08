//
//  TextElement.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Text element representing a run of text
///
/// Text elements:
/// - Are leaf nodes (cannot contain children)
/// - Contain actual text content to be rendered
/// - Inherit font, color, textDecoration, and fontStyle from parent
/// - Flow inline with other text and inline elements
public final class TextElement: LeafElement {

    /// The text content
    public var text: String

    /// Initialize with text content and optional style
    /// - Parameters:
    ///   - text: The text content
    ///   - style: The style for this text element
    public init(text: String, style: Style = Style()) {
        self.text = text
        super.init(style: style)
    }

    public override func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        return visitor.visit(text: self)
    }
}

// MARK: - Convenience Builder Methods

public extension TextElement {

    /// Configure style using a closure
    /// - Parameter configuration: Closure to configure the style
    /// - Returns: Self for chaining
    @discardableResult
    func configureStyle(_ configuration: (Style) -> Void) -> TextElement {
        configuration(style)
        return self
    }

    /// Set the text content
    /// - Parameter text: The new text content
    /// - Returns: Self for chaining
    @discardableResult
    func with(text: String) -> TextElement {
        self.text = text
        return self
    }
}
