//
//  InlineLayout.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// Inline layout (display: inline)
///
/// Inline behavior:
/// - Does not start a new line
/// - Flows with other inline/inline-block elements from left to right
/// - Cannot set width/height (sized by content)
/// - Only horizontal margin/padding are effective for layout
/// - Vertical padding is visual only (doesn't affect layout)
/// - Wraps to next line when doesn't fit
/// - Affected by vertical-align
public final class InlineLayout: ContainerLayout {

    /// Lines of inline content (for multi-line inline wrapping)
    private var lines: [[Layout]] = []

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // Inline elements are sized by their content
        // We need to layout inline children in a line-breaking fashion

        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingRight = resolvedStyle.paddingRight ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0
        let paddingBottom = resolvedStyle.paddingBottom ?? 0

        let contentWidth = availableWidth - paddingLeft - paddingRight

        // Break children into lines
        lines = breakIntoLines(contentWidth: contentWidth)

        // Calculate total size
        var maxWidth: CGFloat = 0
        var totalHeight: CGFloat = paddingTop + paddingBottom

        for line in lines {
            var lineWidth: CGFloat = 0
            var lineHeight: CGFloat = 0

            for child in line {
                let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
                let childMarginRight = child.resolvedStyle.marginRight ?? 0

                lineWidth += childMarginLeft
                let childSize = child.calculateSize(availableWidth: contentWidth - lineWidth)
                lineWidth += childSize.width + childMarginRight

                lineHeight = max(lineHeight, childSize.height)
            }

            maxWidth = max(maxWidth, lineWidth)
            totalHeight += lineHeight
        }

        return CGSize(width: maxWidth + paddingLeft + paddingRight, height: totalHeight)
    }

    public override func performLayout(availableSize: CGSize) {
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0

        var currentY = frame.minY + paddingTop

        // Layout each line
        for line in lines {
            var currentX = frame.minX + paddingLeft
            var lineHeight: CGFloat = 0

            // First pass: calculate line height
            for child in line {
                let childSize = child.calculateSize(availableWidth: availableSize.width)
                lineHeight = max(lineHeight, childSize.height)
            }

            // Second pass: position children
            for child in line {
                let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
                let childMarginRight = child.resolvedStyle.marginRight ?? 0

                currentX += childMarginLeft

                let childSize = child.calculateSize(availableWidth: availableSize.width)

                child.frame = CGRect(
                    x: currentX,
                    y: currentY,
                    width: childSize.width,
                    height: childSize.height
                )

                child.performLayout(availableSize: childSize)

                currentX += childSize.width + childMarginRight
            }

            currentY += lineHeight
        }
    }

    /// Break children into lines based on available width
    private func breakIntoLines(contentWidth: CGFloat) -> [[Layout]] {
        var lines: [[Layout]] = []
        var currentLine: [Layout] = []
        var currentLineWidth: CGFloat = 0

        for child in children {
            let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
            let childMarginRight = child.resolvedStyle.marginRight ?? 0

            let childSize = child.calculateSize(availableWidth: contentWidth - currentLineWidth)
            let childTotalWidth = childMarginLeft + childSize.width + childMarginRight

            // Check if child fits on current line
            if currentLineWidth + childTotalWidth <= contentWidth || currentLine.isEmpty {
                currentLine.append(child)
                currentLineWidth += childTotalWidth
            } else {
                // Start new line
                if !currentLine.isEmpty {
                    lines.append(currentLine)
                }
                currentLine = [child]
                currentLineWidth = childTotalWidth
            }
        }

        // Add last line
        if !currentLine.isEmpty {
            lines.append(currentLine)
        }

        return lines
    }
}
