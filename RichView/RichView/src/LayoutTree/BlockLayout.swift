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
/// - Inline children (TextElement) are merged into a continuous text flow with line wrapping
public final class BlockLayout: ContainerLayout {

    /// Groups of children for layout - each group is either a single block child or merged inline content
    private var layoutGroups: [[Layout]] = []

    /// Merged text layout for inline text groups (created on demand)
    private var mergedTextLayouts: [MergedTextLayout] = []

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

        // Create merged text layouts for inline groups
        mergedTextLayouts = createMergedTextLayouts(contentWidth: contentWidth)

        // Calculate height from groups
        var totalHeight = paddingTop + paddingBottom
        var mergedLayoutIndex = 0

        for group in layoutGroups {
            if group.count == 1 && !isInlineElement(group[0].element) && !isAtomicInlineElement(group[0].element) {
                // Single block-level child
                let child = group[0]
                let childMarginTop = child.resolvedStyle.marginTop ?? 0
                let childMarginBottom = child.resolvedStyle.marginBottom ?? 0

                totalHeight += childMarginTop
                let childSize = child.calculateSize(availableWidth: contentWidth)
                totalHeight += childSize.height
                totalHeight += childMarginBottom
            } else if group.count == 1 && isAtomicInlineElement(group[0].element) {
                // Single InlineBlockElement (atomic inline) - doesn't merge with text
                let child = group[0]
                let childSize = child.calculateSize(availableWidth: contentWidth)
                totalHeight += childSize.height
            } else {
                // Inline children - use merged text layout
                let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                mergedLayoutIndex += 1
                totalHeight += mergedLayout.size.height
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
        var mergedLayoutIndex = 0

        // Layout each group
        for group in layoutGroups {
            if group.count == 1 && !isInlineElement(group[0].element) && !isAtomicInlineElement(group[0].element) {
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
            } else if group.count == 1 && isAtomicInlineElement(group[0].element) {
                // Single InlineBlockElement (atomic inline) - positioned inline but not merged
                let child = group[0]
                let childSize = child.calculateSize(availableWidth: contentWidth)

                child.frame = CGRect(
                    x: frame.minX + paddingLeft,
                    y: currentY,
                    width: childSize.width,
                    height: childSize.height
                )

                child.performLayout(availableSize: childSize)

                currentY += childSize.height
            } else {
                // Inline children - layout using merged text layout
                let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                mergedLayoutIndex += 1

                // Update frames for all children in this group to share the merged layout frame
                // Need to recursively set frames for InlineLayout and InlineBlockLayout children
                for child in group {
                    setMergedLayoutFrame(for: child, frame: CGRect(
                        x: frame.minX + paddingLeft,
                        y: currentY,
                        width: mergedLayout.size.width,
                        height: mergedLayout.size.height
                    ), mergedSize: mergedLayout.size)
                }

                currentY += mergedLayout.size.height
            }
        }
    }

    /// Group consecutive inline children together, separate block children
    private func groupChildren() -> [[Layout]] {
        var groups: [[Layout]] = []
        var currentInlineGroup: [Layout] = []

        for child in children {
            if isInlineElement(child.element) {
                // Add to current inline group (TextElement, InlineElement, AttachmentElement)
                currentInlineGroup.append(child)
            } else if isAtomicInlineElement(child.element) {
                // InlineBlockElement: flush current inline group, add as atomic inline, then continue
                if !currentInlineGroup.isEmpty {
                    groups.append(currentInlineGroup)
                    currentInlineGroup = []
                }
                // Add InlineBlockElement as its own atomic inline group
                // It will be laid out inline but won't merge with text
                groups.append([child])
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

    /// Check if an element should be treated as inline (flows with text)
    private func isInlineElement(_ element: Element) -> Bool {
        // TextElement, AttachmentElement, and InlineElement flow inline with text
        // InlineBlockElement is treated separately - it's inline but atomic (not merged with text)
        return element is TextElement || element is AttachmentElement || element is InlineElement
    }

    /// Check if an element is an atomic inline element (inline-block)
    private func isAtomicInlineElement(_ element: Element) -> Bool {
        return element is InlineBlockElement
    }

    /// Create merged text layouts for inline groups
    private func createMergedTextLayouts(contentWidth: CGFloat) -> [MergedTextLayout] {
        var layouts: [MergedTextLayout] = []

        for group in layoutGroups {
            // Only process inline groups
            if group.isEmpty || (group.count == 1 && !isInlineElement(group[0].element)) {
                continue
            }

            // Merge all text elements in this group into one attributed string
            // Need to recursively collect TextLayouts from InlineElement and InlineBlockElement
            let mergedAttrString = NSMutableAttributedString()
            var textLayoutMapping: [(range: NSRange, layout: TextLayout)] = []

            for layout in group {
                // Recursively collect all TextLayouts
                collectTextLayouts(from: layout, into: &textLayoutMapping, mergedString: mergedAttrString)
            }

            // Calculate layout for merged text
            let framesetter = CTFramesetterCreateWithAttributedString(mergedAttrString)
            let constraints = CGSize(width: contentWidth, height: .greatestFiniteMagnitude)
            let suggestedSize = CTFramesetterSuggestFrameSizeWithConstraints(
                framesetter,
                CFRangeMake(0, mergedAttrString.length),
                nil,
                constraints,
                nil
            )

            let path = CGPath(rect: CGRect(origin: .zero, size: suggestedSize), transform: nil)
            let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, mergedAttrString.length), path, nil)

            guard let lines = CTFrameGetLines(frame) as? [CTLine] else {
                continue
            }

            var origins = [CGPoint](repeating: .zero, count: lines.count)
            CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), &origins)

            let size = CGSize(width: ceil(suggestedSize.width), height: ceil(suggestedSize.height))

            // Store merged layout data in each TextLayout
            for (_, textLayout) in textLayoutMapping {
                textLayout.setMergedLayoutData(lines: lines, lineOrigins: origins, size: size)
            }

            layouts.append(MergedTextLayout(
                lines: lines,
                lineOrigins: origins,
                size: size,
                attributedString: mergedAttrString
            ))
        }

        return layouts
    }

    /// Recursively collect TextLayouts from a layout and its children
    private func collectTextLayouts(from layout: Layout, into mapping: inout [(range: NSRange, layout: TextLayout)], mergedString: NSMutableAttributedString) {
        if let textLayout = layout as? TextLayout {
            // Direct TextLayout
            let startLength = mergedString.length
            let textElement = layout.element as! TextElement
            let attrString = createAttributedString(for: textElement, style: layout.resolvedStyle)
            mergedString.append(attrString)

            let range = NSRange(location: startLength, length: attrString.length)
            mapping.append((range: range, layout: textLayout))
        } else if layout is InlineLayout {
            // InlineLayout: recursively collect from children
            // Note: InlineBlockLayout is NOT included here - it's atomic
            for child in layout.children {
                collectTextLayouts(from: child, into: &mapping, mergedString: mergedString)
            }
        }
    }

    /// Recursively set frame for a layout and its children (for merged text flow)
    private func setMergedLayoutFrame(for layout: Layout, frame: CGRect, mergedSize: CGSize) {
        layout.frame = frame

        if layout is TextLayout {
            // TextLayout: just call performLayout
            layout.performLayout(availableSize: mergedSize)
        } else if layout is InlineLayout {
            // InlineLayout: recursively set frames for children
            // Note: InlineBlockLayout is NOT included here - it's atomic
            for child in layout.children {
                setMergedLayoutFrame(for: child, frame: frame, mergedSize: mergedSize)
            }
        }
    }

    /// Create attributed string for a text element
    private func createAttributedString(for textElement: TextElement, style: Style) -> NSAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [:]

        // Font
        if let font = style.font {
            attributes[.font] = font
        }

        // Color
        if let color = style.color {
            attributes[.foregroundColor] = color
        }

        // Text decoration (underline, line-through)
        if let textDecoration = style.textDecoration {
            switch textDecoration {
            case .underline:
                attributes[.underlineStyle] = NSUnderlineStyle.single.rawValue
            case .lineThrough:
                attributes[.strikethroughStyle] = NSUnderlineStyle.single.rawValue
            case .none:
                break
            }
        }

        // Font style (italic)
        if let fontStyle = style.fontStyle, fontStyle == .italic {
            if let currentFont = attributes[.font] as? UIFont {
                let fontDescriptor = currentFont.fontDescriptor.withSymbolicTraits(.traitItalic)
                if let descriptor = fontDescriptor {
                    attributes[.font] = UIFont(descriptor: descriptor, size: currentFont.pointSize)
                }
            }
        }

        return NSAttributedString(string: textElement.text, attributes: attributes)
    }
}

/// Helper struct to store merged text layout data
struct MergedTextLayout {
    let lines: [CTLine]
    let lineOrigins: [CGPoint]
    let size: CGSize
    let attributedString: NSAttributedString
}
