//
//  Layout.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// Layout node corresponding to an Element in the ElementTree
///
/// Each Layout node is responsible for:
/// - Calculating its size and position
/// - Managing child layout nodes
/// - Rendering itself using CoreText or UIKit
public protocol Layout: AnyObject {

    /// The source element this layout represents
    var element: Element { get }

    /// Resolved style with inheritance applied
    var resolvedStyle: Style { get }

    /// The calculated frame of this layout
    var frame: CGRect { get set }

    /// Parent layout node
    var parent: Layout? { get set }

    /// Child layout nodes
    var children: [Layout] { get set }

    /// Calculate the size needed for this layout given available width
    /// - Parameter availableWidth: The maximum width available
    /// - Returns: The calculated size
    func calculateSize(availableWidth: CGFloat) -> CGSize

    /// Perform layout for this node and its children
    /// - Parameter availableSize: The available size for layout
    func performLayout(availableSize: CGSize)

    /// Render this layout node to a graphics context
    /// - Parameter context: The graphics context to render to
    func render(in context: CGContext)
}

/// Base class for container layouts (Block, InlineBlock, Inline)
open class ContainerLayout: Layout {

    public let element: Element
    public var resolvedStyle: Style
    public var frame: CGRect = .zero
    public weak var parent: Layout?
    public var children: [Layout] = []

    public init(element: Element) {
        self.element = element
        self.resolvedStyle = element.resolvedStyle
    }

    open func calculateSize(availableWidth: CGFloat) -> CGSize {
        fatalError("Subclasses must override calculateSize")
    }

    open func performLayout(availableSize: CGSize) {
        fatalError("Subclasses must override performLayout")
    }

    open func render(in context: CGContext) {
        // Render background
        renderBackground(in: context)

        // Render border
        renderBorder(in: context)

        // Render children
        for child in children {
            child.render(in: context)
        }
    }

    /// Render background color if present
    func renderBackground(in context: CGContext) {
        guard let backgroundColor = resolvedStyle.backgroundColor else { return }

        context.saveGState()
        context.setFillColor(backgroundColor.cgColor)

        let backgroundRect = frame
        if let cornerRadius = resolvedStyle.cornerRadius, cornerRadius > 0 {
            let path = UIBezierPath(roundedRect: backgroundRect, cornerRadius: cornerRadius)
            context.addPath(path.cgPath)
            context.fillPath()
        } else {
            context.fill(backgroundRect)
        }

        context.restoreGState()
    }

    /// Render border if present
    func renderBorder(in context: CGContext) {
        guard let borderColor = resolvedStyle.borderColor,
              let borderWidth = resolvedStyle.borderWidth,
              borderWidth > 0 else { return }

        context.saveGState()
        context.setStrokeColor(borderColor.cgColor)
        context.setLineWidth(borderWidth)

        let borderRect = frame.insetBy(dx: borderWidth / 2, dy: borderWidth / 2)
        if let cornerRadius = resolvedStyle.cornerRadius, cornerRadius > 0 {
            let path = UIBezierPath(roundedRect: borderRect, cornerRadius: cornerRadius)
            context.addPath(path.cgPath)
            context.strokePath()
        } else {
            context.stroke(borderRect)
        }

        context.restoreGState()
    }

    /// Get the content rect (excluding padding)
    var contentRect: CGRect {
        let paddingTop = resolvedStyle.paddingTop ?? 0
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingRight = resolvedStyle.paddingRight ?? 0
        let paddingBottom = resolvedStyle.paddingBottom ?? 0

        return CGRect(
            x: frame.minX + paddingLeft,
            y: frame.minY + paddingTop,
            width: frame.width - paddingLeft - paddingRight,
            height: frame.height - paddingTop - paddingBottom
        )
    }
}

/// Base class for leaf layouts (Text, Attachment)
open class LeafLayout: Layout {

    public let element: Element
    public var resolvedStyle: Style
    public var frame: CGRect = .zero
    public weak var parent: Layout?
    public var children: [Layout] = []

    public init(element: Element) {
        self.element = element
        self.resolvedStyle = element.resolvedStyle
    }

    open func calculateSize(availableWidth: CGFloat) -> CGSize {
        fatalError("Subclasses must override calculateSize")
    }

    open func performLayout(availableSize: CGSize) {
        // Leaf nodes don't layout children
    }

    open func render(in context: CGContext) {
        fatalError("Subclasses must override render")
    }
}
