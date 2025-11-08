//
//  InlineBlockLayout.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Inline-block layout (display: inline-block)
///
/// Inline-block behavior:
/// - Flows inline with other inline/inline-block elements
/// - Can set explicit width and height
/// - All margin/padding directions are effective
/// - Affected by vertical-align
/// - Wraps to next line if doesn't fit
public final class InlineBlockLayout: ContainerLayout {

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // Get padding
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingRight = resolvedStyle.paddingRight ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0
        let paddingBottom = resolvedStyle.paddingBottom ?? 0

        // Check for explicit dimensions
        let width: CGFloat
        if let explicitWidth = resolvedStyle.width {
            width = explicitWidth
        } else {
            // Calculate width from content
            var maxChildWidth: CGFloat = 0
            let contentWidth = availableWidth - paddingLeft - paddingRight

            for child in children {
                let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
                let childMarginRight = child.resolvedStyle.marginRight ?? 0
                let childSize = child.calculateSize(availableWidth: contentWidth)
                maxChildWidth = max(maxChildWidth, childSize.width + childMarginLeft + childMarginRight)
            }

            width = maxChildWidth + paddingLeft + paddingRight
        }

        let height: CGFloat
        if let explicitHeight = resolvedStyle.height {
            height = explicitHeight
        } else {
            // Calculate height from children (similar to block)
            var totalHeight = paddingTop + paddingBottom

            let contentWidth = width - paddingLeft - paddingRight
            for child in children {
                let childMarginTop = child.resolvedStyle.marginTop ?? 0
                let childMarginBottom = child.resolvedStyle.marginBottom ?? 0

                totalHeight += childMarginTop

                let childSize = child.calculateSize(availableWidth: contentWidth)
                totalHeight += childSize.height

                totalHeight += childMarginBottom
            }

            height = totalHeight
        }

        return CGSize(width: width, height: height)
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

        // Layout children vertically (internal layout is like block)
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
