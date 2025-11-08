//
//  Element.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Base protocol for all elements in the ElementTree
public protocol Element: AnyObject {

    /// The style associated with this element
    var style: Style { get set }

    /// The parent element (nil for root)
    var parent: Element? { get set }

    /// Child elements (empty for leaf nodes)
    var children: [Element] { get set }

    /// Resolved style after inheritance from parent
    var resolvedStyle: Style { get }

    /// Add a child element
    /// - Parameter child: The child element to add
    func addChild(_ child: Element)

    /// Remove a child element
    /// - Parameter child: The child element to remove
    func removeChild(_ child: Element)

    /// Remove all children
    func removeAllChildren()

    /// Accept a visitor for traversal
    /// - Parameter visitor: The visitor to accept
    func accept<V: ElementVisitor>(_ visitor: V) -> V.Result
}

/// Default implementations
public extension Element {

    var resolvedStyle: Style {
        return style.resolved(withParent: parent?.resolvedStyle)
    }

    func addChild(_ child: Element) {
        children.append(child)
        child.parent = self
    }

    func removeChild(_ child: Element) {
        if let index = children.firstIndex(where: { $0 === child }) {
            children.remove(at: index)
            child.parent = nil
        }
    }

    func removeAllChildren() {
        children.forEach { $0.parent = nil }
        children.removeAll()
    }
}

/// Visitor protocol for traversing the element tree
public protocol ElementVisitor {
    associatedtype Result

    func visit(block: BlockElement) -> Result
    func visit(inlineBlock: InlineBlockElement) -> Result
    func visit(inline: InlineElement) -> Result
    func visit(text: TextElement) -> Result
    func visit(attachment: AttachmentElement) -> Result
}

/// Base class for container elements that can have children
open class ContainerElement: Element {

    public var style: Style
    public weak var parent: Element?
    public var children: [Element] = []

    public init(style: Style = Style()) {
        self.style = style
    }

    open func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        fatalError("Subclasses must implement accept(_:)")
    }
}

/// Base class for leaf elements that cannot have children
open class LeafElement: Element {

    public var style: Style
    public weak var parent: Element?
    public var children: [Element] = []

    public init(style: Style = Style()) {
        self.style = style
    }

    public func addChild(_ child: Element) {
        // Leaf elements cannot have children
        assertionFailure("Leaf elements cannot have children")
    }

    open func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        fatalError("Subclasses must implement accept(_:)")
    }
}
