//
//  BlockLayout.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Block-level layout (display: block)
///
/// Block layout behavior:
/// - Takes full width by default (width: 100%)
/// - Starts on a new line
/// - Can set explicit width and height
/// - All margin/padding directions are effective
/// - Children stack vertically
public final class BlockLayout: ContainerLayout {

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // Get padding
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingRight = resolvedStyle.paddingRight ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0
        let paddingBottom = resolvedStyle.paddingBottom ?? 0

        // Calculate content width
        let contentWidth = availableWidth - paddingLeft - paddingRight

        // Check for explicit width
        let width: CGFloat
        if let explicitWidth = resolvedStyle.width {
            width = explicitWidth
        } else {
            // Block elements take full available width by default
            width = availableWidth
        }

        // Check for explicit height
        if let explicitHeight = resolvedStyle.height {
            return CGSize(width: width, height: explicitHeight)
        }

        // Calculate height from children
        var totalHeight = paddingTop + paddingBottom

        for child in children {
            let childMarginTop = child.resolvedStyle.marginTop ?? 0
            let childMarginBottom = child.resolvedStyle.marginBottom ?? 0

            totalHeight += childMarginTop

            let childSize = child.calculateSize(availableWidth: contentWidth)
            totalHeight += childSize.height

            totalHeight += childMarginBottom
        }

        return CGSize(width: width, height: totalHeight)
    }

    public override func performLayout(availableSize: CGSize) {
        // Get padding
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0
        let paddingRight = resolvedStyle.paddingRight ?? 0

        // Calculate content width
        let contentWidth = availableSize.width - paddingLeft - paddingRight

        // Start position for children
        var currentY = frame.minY + paddingTop

        // Layout children vertically
        for child in children {
            let childMarginTop = child.resolvedStyle.marginTop ?? 0
            let childMarginBottom = child.resolvedStyle.marginBottom ?? 0
            let childMarginLeft = child.resolvedStyle.marginLeft ?? 0

            currentY += childMarginTop

            let childSize = child.calculateSize(availableWidth: contentWidth)

            child.frame = CGRect(
                x: frame.minX + paddingLeft + childMarginLeft,
                y: currentY,
                width: childSize.width,
                height: childSize.height
            )

            child.performLayout(availableSize: childSize)

            currentY += childSize.height + childMarginBottom
        }
    }
}
