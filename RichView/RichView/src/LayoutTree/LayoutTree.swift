//
//  LayoutTree.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// LayoutTree manages the layout hierarchy and rendering
///
/// The LayoutTree is generated from an ElementTree and is responsible for:
/// - Converting Elements to Layout nodes
/// - Calculating layout (sizes and positions)
/// - Rendering the layout tree to a graphics context
public final class LayoutTree {

    /// The root layout node
    public private(set) var root: Layout

    /// The source ElementTree
    public let elementTree: ElementTree

    /// Available size for layout
    public var availableSize: CGSize = .zero

    /// Create a LayoutTree from an ElementTree
    /// - Parameter elementTree: The source element tree
    public init(elementTree: ElementTree) {
        self.elementTree = elementTree
        self.root = LayoutTree.createLayout(from: elementTree.root)
        buildLayoutHierarchy(layout: self.root, element: elementTree.root)
    }

    /// Perform layout calculation with given available size
    /// - Parameter availableSize: The size available for layout
    public func layout(availableSize: CGSize) {
        self.availableSize = availableSize

        // Calculate size
        let size = root.calculateSize(availableWidth: availableSize.width)

        // Set root frame
        root.frame = CGRect(origin: .zero, size: size)

        // Perform layout
        root.performLayout(availableSize: size)
    }

    /// Render the layout tree to a graphics context
    /// - Parameter context: The graphics context to render to
    public func render(in context: CGContext) {
        root.render(in: context)
    }

    // MARK: - Private Helpers

    /// Create appropriate Layout node from Element
    private static func createLayout(from element: Element) -> Layout {
        switch element {
        case is BlockElement:
            return BlockLayout(element: element)
        case is InlineBlockElement:
            return InlineBlockLayout(element: element)
        case is InlineElement:
            return InlineLayout(element: element)
        case is TextElement:
            return TextLayout(element: element)
        case is AttachmentElement:
            return AttachmentLayout(element: element)
        default:
            // Fallback to block layout
            return BlockLayout(element: element)
        }
    }

    /// Build the layout hierarchy from element hierarchy
    private func buildLayoutHierarchy(layout: Layout, element: Element) {
        for childElement in element.children {
            let childLayout = LayoutTree.createLayout(from: childElement)
            childLayout.parent = layout
            layout.children.append(childLayout)

            // Recursively build children
            buildLayoutHierarchy(layout: childLayout, element: childElement)
        }
    }
}

// MARK: - Debug Description

extension LayoutTree: CustomStringConvertible {

    public var description: String {
        var result = "LayoutTree (size: \(availableSize))\n"
        result += descriptionRecursive(root, indent: 0)
        return result
    }

    private func descriptionRecursive(_ layout: Layout, indent: Int) -> String {
        let indentStr = String(repeating: "  ", count: indent)
        var result = indentStr

        switch layout {
        case is BlockLayout:
            result += "BlockLayout"
        case is InlineBlockLayout:
            result += "InlineBlockLayout"
        case is InlineLayout:
            result += "InlineLayout"
        case is TextLayout:
            let textLayout = layout as! TextLayout
            let textElement = textLayout.element as! TextElement
            result += "TextLayout(\"\(textElement.text)\")"
        case is AttachmentLayout:
            result += "AttachmentLayout"
        default:
            result += "UnknownLayout"
        }

        result += " frame: \(layout.frame)\n"

        for child in layout.children {
            result += descriptionRecursive(child, indent: indent + 1)
        }

        return result
    }
}
