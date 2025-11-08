//
//  BlockElement.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Block-level element with layout similar to CSS `display: block`
///
/// Block elements:
/// - Take up the full width available by default
/// - Start on a new line
/// - Can contain other block, inline-block, inline, text, or attachment elements
/// - Respond to width, height, margin, padding, background, border properties
public final class BlockElement: ContainerElement {

    public override init(style: Style = Style()) {
        super.init(style: style)
    }

    /// Convenience initializer with children
    /// - Parameters:
    ///   - style: The style for this block
    ///   - children: Child elements to add
    public convenience init(style: Style = Style(), children: [Element]) {
        self.init(style: style)
        children.forEach { self.addChild($0) }
    }

    public override func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        return visitor.visit(block: self)
    }
}

// MARK: - Convenience Builder Methods

public extension BlockElement {

    /// Add multiple children at once
    /// - Parameter elements: Elements to add as children
    /// - Returns: Self for chaining
    @discardableResult
    func with(children elements: [Element]) -> BlockElement {
        elements.forEach { addChild($0) }
        return self
    }

    /// Configure style using a closure
    /// - Parameter configuration: Closure to configure the style
    /// - Returns: Self for chaining
    @discardableResult
    func configureStyle(_ configuration: (Style) -> Void) -> BlockElement {
        configuration(style)
        return self
    }
}
