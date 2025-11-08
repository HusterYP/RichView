//
//  InlineBlockElement.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Inline-block element with layout similar to CSS `display: inline-block`
///
/// Inline-block elements:
/// - Flow inline with text and other inline elements
/// - Can have width and height set explicitly
/// - Respect padding, margin, and border properties
/// - Can contain other elements
/// - Do not force a line break before or after
public final class InlineBlockElement: ContainerElement {

    public override init(style: Style = Style()) {
        super.init(style: style)
    }

    /// Convenience initializer with children
    /// - Parameters:
    ///   - style: The style for this inline-block
    ///   - children: Child elements to add
    public convenience init(style: Style = Style(), children: [Element]) {
        self.init(style: style)
        children.forEach { self.addChild($0) }
    }

    public override func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        return visitor.visit(inlineBlock: self)
    }
}

// MARK: - Convenience Builder Methods

public extension InlineBlockElement {

    /// Add multiple children at once
    /// - Parameter elements: Elements to add as children
    /// - Returns: Self for chaining
    @discardableResult
    func with(children elements: [Element]) -> InlineBlockElement {
        elements.forEach { addChild($0) }
        return self
    }

    /// Configure style using a closure
    /// - Parameter configuration: Closure to configure the style
    /// - Returns: Self for chaining
    @discardableResult
    func configureStyle(_ configuration: (Style) -> Void) -> InlineBlockElement {
        configuration(style)
        return self
    }
}
