//
//  InlineElement.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Inline element with layout similar to CSS `display: inline`
///
/// Inline elements:
/// - Flow inline with text
/// - Do not respect width/height properties
/// - Only respect horizontal margin and padding (not vertical)
/// - Can contain text and other inline elements
/// - Primarily used for text formatting (bold, italic, colored text spans, etc.)
public final class InlineElement: ContainerElement {

    public override init(style: Style = Style()) {
        super.init(style: style)
    }

    /// Convenience initializer with children
    /// - Parameters:
    ///   - style: The style for this inline element
    ///   - children: Child elements to add
    public convenience init(style: Style = Style(), children: [Element]) {
        self.init(style: style)
        children.forEach { self.addChild($0) }
    }

    public override func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        return visitor.visit(inline: self)
    }
}

// MARK: - Convenience Builder Methods

public extension InlineElement {

    /// Add multiple children at once
    /// - Parameter elements: Elements to add as children
    /// - Returns: Self for chaining
    @discardableResult
    func with(children elements: [Element]) -> InlineElement {
        elements.forEach { addChild($0) }
        return self
    }

    /// Configure style using a closure
    /// - Parameter configuration: Closure to configure the style
    /// - Returns: Self for chaining
    @discardableResult
    func configureStyle(_ configuration: (Style) -> Void) -> InlineElement {
        configuration(style)
        return self
    }
}
