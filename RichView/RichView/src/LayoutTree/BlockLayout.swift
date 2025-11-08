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
/// - Children stack vertically if they are block-level
/// - Inline children (TextElement) flow horizontally and wrap as needed
public final class BlockLayout: ContainerLayout {

    /// Groups of children for layout - each group is either a single block child or a line of inline children
    private var layoutGroups: [[Layout]] = []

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

        // Group children into block and inline groups
        layoutGroups = groupChildren()

        // Calculate height from groups
        var totalHeight = paddingTop + paddingBottom

        for group in layoutGroups {
            if group.count == 1 && !isInlineElement(group[0].element) {
                // Single block-level child
                let child = group[0]
                let childMarginTop = child.resolvedStyle.marginTop ?? 0
                let childMarginBottom = child.resolvedStyle.marginBottom ?? 0

                totalHeight += childMarginTop
                let childSize = child.calculateSize(availableWidth: contentWidth)
                totalHeight += childSize.height
                totalHeight += childMarginBottom
            } else {
                // Inline children - calculate as a line
                let lineHeight = calculateInlineGroupHeight(group, contentWidth: contentWidth)
                totalHeight += lineHeight
            }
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

        // Start position for groups
        var currentY = frame.minY + paddingTop

        // Layout each group
        for group in layoutGroups {
            if group.count == 1 && !isInlineElement(group[0].element) {
                // Single block-level child
                let child = group[0]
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
            } else {
                // Inline children - layout horizontally with wrapping
                currentY = layoutInlineGroup(group, startY: currentY, startX: frame.minX + paddingLeft, contentWidth: contentWidth)
            }
        }
    }

    /// Group consecutive inline children together, separate block children
    private func groupChildren() -> [[Layout]] {
        var groups: [[Layout]] = []
        var currentInlineGroup: [Layout] = []

        for child in children {
            if isInlineElement(child.element) {
                // Add to current inline group
                currentInlineGroup.append(child)
            } else {
                // Block element - flush current inline group if any
                if !currentInlineGroup.isEmpty {
                    groups.append(currentInlineGroup)
                    currentInlineGroup = []
                }
                // Add block element as its own group
                groups.append([child])
            }
        }

        // Flush remaining inline group
        if !currentInlineGroup.isEmpty {
            groups.append(currentInlineGroup)
        }

        return groups
    }

    /// Check if an element should be treated as inline
    private func isInlineElement(_ element: Element) -> Bool {
        // TextElement and AttachmentElement are inline by default
        return element is TextElement || element is AttachmentElement
    }

    /// Calculate the total height needed for a group of inline children
    private func calculateInlineGroupHeight(_ group: [Layout], contentWidth: CGFloat) -> CGFloat {
        // Break into lines
        let lines = breakInlineGroupIntoLines(group, contentWidth: contentWidth)

        var totalHeight: CGFloat = 0
        for line in lines {
            var lineHeight: CGFloat = 0
            for child in line {
                let childSize = child.calculateSize(availableWidth: contentWidth)
                lineHeight = max(lineHeight, childSize.height)
            }
            totalHeight += lineHeight
        }

        return totalHeight
    }

    /// Layout a group of inline children with line wrapping
    private func layoutInlineGroup(_ group: [Layout], startY: CGFloat, startX: CGFloat, contentWidth: CGFloat) -> CGFloat {
        // Break into lines
        let lines = breakInlineGroupIntoLines(group, contentWidth: contentWidth)

        var currentY = startY

        // Layout each line
        for line in lines {
            var currentX = startX
            var lineHeight: CGFloat = 0

            // First pass: calculate line height
            for child in line {
                let childSize = child.calculateSize(availableWidth: contentWidth)
                lineHeight = max(lineHeight, childSize.height)
            }

            // Second pass: position children
            for child in line {
                let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
                let childMarginRight = child.resolvedStyle.marginRight ?? 0

                currentX += childMarginLeft

                let childSize = child.calculateSize(availableWidth: contentWidth)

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

        return currentY
    }

    /// Break inline children into lines based on available width
    private func breakInlineGroupIntoLines(_ group: [Layout], contentWidth: CGFloat) -> [[Layout]] {
        var lines: [[Layout]] = []
        var currentLine: [Layout] = []
        var currentLineWidth: CGFloat = 0

        for child in group {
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
