//
//  RenderTree.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// RenderTree is a tree of RenderNodes built from a LayoutTree
///
/// It separates the rendering concern from layout calculation:
/// - LayoutTree: calculates positions and sizes
/// - RenderTree: performs actual drawing
public final class RenderTree {

    /// Root render node
    public let root: RenderNode

    /// Total size of the render tree
    public var size: CGSize {
        return root.frame.size
    }

    /// Create a RenderTree from a LayoutTree
    /// - Parameter layoutTree: The layout tree with calculated frames
    public init(layoutTree: LayoutTree) {
        self.root = RenderTree.createRenderNode(from: layoutTree.root, rootFrame: layoutTree.root.frame)
    }

    /// Render the entire tree to a graphics context
    /// - Parameter context: The graphics context to render to
    public func render(in context: CGContext) {
        let containerHeight = root.frame.height
        root.render(in: context, containerHeight: containerHeight)
    }

    /// Create a render node from a layout node
    private static func createRenderNode(from layout: Layout, rootFrame: CGRect) -> RenderNode {
        let renderNode: RenderNode

        switch layout {
        case let blockLayout as BlockLayout:
            renderNode = BlockRenderNode(frame: blockLayout.frame, resolvedStyle: blockLayout.resolvedStyle, rootFrame: rootFrame)

        case let inlineBlockLayout as InlineBlockLayout:
            renderNode = InlineBlockRenderNode(frame: inlineBlockLayout.frame, resolvedStyle: inlineBlockLayout.resolvedStyle, rootFrame: rootFrame)

        case let inlineLayout as InlineLayout:
            renderNode = InlineRenderNode(frame: inlineLayout.frame, resolvedStyle: inlineLayout.resolvedStyle, rootFrame: rootFrame)

        case let textLayout as TextLayout:
            // Get CoreText data from TextLayout
            let (ctLines, lineOrigins, size) = textLayout.getCoreTextData()
            renderNode = TextRenderNode(
                frame: textLayout.frame,
                resolvedStyle: textLayout.resolvedStyle,
                ctLines: ctLines,
                lineOrigins: lineOrigins,
                textSize: size
            )

        case let attachmentLayout as AttachmentLayout:
            let attachmentElement = attachmentLayout.element as! AttachmentElement
            renderNode = AttachmentRenderNode(
                frame: attachmentLayout.frame,
                resolvedStyle: attachmentLayout.resolvedStyle,
                attachment: attachmentElement.content
            )

        default:
            fatalError("Unknown layout type: \(type(of: layout))")
        }

        // Recursively create render nodes for children
        if let containerNode = renderNode as? ContainerRenderNode {
            containerNode.children = layout.children.map { createRenderNode(from: $0, rootFrame: rootFrame) }
        }

        return renderNode
    }

    /// Get a textual description of the render tree
    public var description: String {
        var result = "RenderTree (size: \(size))\n"
        describeNode(root, indent: 0, result: &result)
        return result
    }

    private func describeNode(_ node: RenderNode, indent: Int, result: inout String) {
        let prefix = String(repeating: "  ", count: indent)

        let typeName = String(describing: type(of: node))
        result += "\(prefix)\(typeName) frame: \(node.frame)\n"

        for child in node.children {
            describeNode(child, indent: indent + 1, result: &result)
        }
    }
}
