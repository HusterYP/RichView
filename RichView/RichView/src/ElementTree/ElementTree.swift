//
//  ElementTree.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// ElementTree represents the entire rich text structure
///
/// The tree consists of a hierarchy of elements:
/// - Block: Block-level containers (display: block)
/// - InlineBlock: Inline-block containers (display: inline-block)
/// - Inline: Inline containers for text formatting (display: inline)
/// - Text: Text content leaf nodes
/// - Attachment: Custom content leaf nodes (images, views, etc.)
///
/// Example structure:
/// ```
/// ElementTree
///   └─ BlockElement (root)
///       ├─ BlockElement (paragraph)
///       │   ├─ TextElement("Hello ")
///       │   ├─ InlineElement (bold)
///       │   │   └─ TextElement("world")
///       │   └─ TextElement("!")
///       └─ BlockElement (paragraph)
///           ├─ TextElement("This is ")
///           └─ AttachmentElement(image)
/// ```
public final class ElementTree {

    /// The root element of the tree
    public private(set) var root: Element

    /// Initialize with a root element
    /// - Parameter root: The root element (typically a BlockElement)
    public init(root: Element) {
        self.root = root
    }

    /// Initialize with an empty block as root
    public convenience init() {
        self.init(root: BlockElement())
    }

    /// Replace the root element
    /// - Parameter newRoot: The new root element
    public func setRoot(_ newRoot: Element) {
        self.root = newRoot
    }

    // MARK: - Tree Traversal

    /// Traverse the tree in depth-first order
    /// - Parameter visitor: The visitor to apply to each element
    public func traverse<V: ElementVisitor>(_ visitor: V) -> [V.Result] {
        var results: [V.Result] = []
        traverseRecursive(root, visitor: visitor, results: &results)
        return results
    }

    private func traverseRecursive<V: ElementVisitor>(
        _ element: Element,
        visitor: V,
        results: inout [V.Result]
    ) {
        results.append(element.accept(visitor))

        for child in element.children {
            traverseRecursive(child, visitor: visitor, results: &results)
        }
    }

    /// Traverse the tree and execute a closure for each element
    /// - Parameter visit: Closure to execute for each element
    public func forEach(_ visit: (Element) -> Void) {
        forEachRecursive(root, visit: visit)
    }

    private func forEachRecursive(_ element: Element, visit: (Element) -> Void) {
        visit(element)
        element.children.forEach { forEachRecursive($0, visit: visit) }
    }

    // MARK: - Query Methods

    /// Find all elements matching a predicate
    /// - Parameter predicate: The predicate to match
    /// - Returns: Array of matching elements
    public func findAll(where predicate: (Element) -> Bool) -> [Element] {
        var results: [Element] = []
        forEach { element in
            if predicate(element) {
                results.append(element)
            }
        }
        return results
    }

    /// Find the first element matching a predicate
    /// - Parameter predicate: The predicate to match
    /// - Returns: The first matching element, or nil
    public func findFirst(where predicate: (Element) -> Bool) -> Element? {
        var result: Element?
        findFirstRecursive(root, predicate: predicate, result: &result)
        return result
    }

    private func findFirstRecursive(
        _ element: Element,
        predicate: (Element) -> Bool,
        result: inout Element?
    ) {
        guard result == nil else { return }

        if predicate(element) {
            result = element
            return
        }

        for child in element.children {
            findFirstRecursive(child, predicate: predicate, result: &result)
        }
    }

    /// Get all text elements in the tree
    /// - Returns: Array of all TextElement nodes
    public func allTextElements() -> [TextElement] {
        return findAll { $0 is TextElement } as! [TextElement]
    }

    /// Get all attachment elements in the tree
    /// - Returns: Array of all AttachmentElement nodes
    public func allAttachmentElements() -> [AttachmentElement] {
        return findAll { $0 is AttachmentElement } as! [AttachmentElement]
    }

    /// Get the concatenated text content of all text elements
    /// - Returns: The full text content
    public func textContent() -> String {
        return allTextElements().map { $0.text }.joined()
    }

    // MARK: - Statistics

    /// Get the total number of elements in the tree
    public var elementCount: Int {
        var count = 0
        forEach { _ in count += 1 }
        return count
    }

    /// Get the depth of the tree
    public var depth: Int {
        return depthRecursive(root)
    }

    private func depthRecursive(_ element: Element) -> Int {
        guard !element.children.isEmpty else { return 1 }
        let childDepths = element.children.map { depthRecursive($0) }
        return 1 + (childDepths.max() ?? 0)
    }
}

// MARK: - Debug Description

extension ElementTree: CustomStringConvertible {

    public var description: String {
        var result = "ElementTree (elements: \(elementCount), depth: \(depth))\n"
        result += descriptionRecursive(root, indent: 0)
        return result
    }

    private func descriptionRecursive(_ element: Element, indent: Int) -> String {
        let indentStr = String(repeating: "  ", count: indent)
        var result = indentStr

        switch element {
        case let block as BlockElement:
            result += "Block"
        case let inlineBlock as InlineBlockElement:
            result += "InlineBlock"
        case let inline as InlineElement:
            result += "Inline"
        case let text as TextElement:
            result += "Text(\"\(text.text)\")"
        case let attachment as AttachmentElement:
            result += "Attachment"
        default:
            result += "Unknown"
        }

        result += "\n"

        for child in element.children {
            result += descriptionRecursive(child, indent: indent + 1)
        }

        return result
    }
}
