//
//  RenderNode.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// RenderNode is responsible for rendering a laid-out element
///
/// RenderNode receives layout information (frame, style) from LayoutTree
/// and performs the actual drawing to a graphics context.
public protocol RenderNode: AnyObject {

    /// The frame to render in (from layout calculation)
    var frame: CGRect { get }

    var rootFrame: CGRect { get }

    /// The resolved style (from layout calculation)
    var resolvedStyle: Style { get }

    /// Child render nodes
    var children: [RenderNode] { get }

    /// Render this node to a graphics context
    /// - Parameters:
    ///   - context: The graphics context to render to
    ///   - containerHeight: The height of the root container (for coordinate transformation)
    func render(in context: CGContext, containerHeight: CGFloat)
}

/// Base class for container render nodes
open class ContainerRenderNode: RenderNode {

    public let frame: CGRect
    public let resolvedStyle: Style
    public var children: [RenderNode] = []
    public let rootFrame: CGRect

    public init(frame: CGRect, resolvedStyle: Style, rootFrame: CGRect) {
        self.frame = frame
        self.rootFrame = rootFrame
        self.resolvedStyle = resolvedStyle
    }

    open func render(in context: CGContext, containerHeight: CGFloat) {
        // Render background
        renderBackground(in: context)

        // Render border
        renderBorder(in: context)

        // Render children
        for child in children {
            child.render(in: context, containerHeight: containerHeight)
        }
    }

    /// Render background color if present
    func renderBackground(in context: CGContext) {
        guard let backgroundColor = resolvedStyle.backgroundColor else { return }

        context.saveGState()
        context.setFillColor(backgroundColor.cgColor)

        let backgroundRect = CGRect(x: frame.minX, y: rootFrame.height - frame.maxY, width: frame.width, height: frame.height)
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
}

/// Base class for leaf render nodes
open class LeafRenderNode: RenderNode {
    public var rootFrame: CGRect = .zero

    public let frame: CGRect
    public let resolvedStyle: Style
    public var children: [RenderNode] { return [] }

    public init(frame: CGRect, resolvedStyle: Style) {
        self.frame = frame
        self.resolvedStyle = resolvedStyle
    }

    open func render(in context: CGContext, containerHeight: CGFloat) {
        fatalError("Subclasses must override render")
    }
}
