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

        // Create merged text layouts for inline groups (only for text elements, not InlineBlockElements)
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
            } else {
                // Inline group - calculate height by laying out elements horizontally
                var groupHeight: CGFloat = 0

                // Check if group has merged text
                let hasMergedText = group.contains { !isAtomicInlineElement($0.element) }
                if hasMergedText && mergedLayoutIndex < mergedTextLayouts.count {
                    let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                    mergedLayoutIndex += 1
                    groupHeight = max(groupHeight, mergedLayout.size.height)
                }

                // Add InlineBlockElement heights
                for child in group {
                    if isAtomicInlineElement(child.element) {
                        let childSize = child.calculateSize(availableWidth: contentWidth)
                        groupHeight = max(groupHeight, childSize.height)
                    }
                }

                totalHeight += groupHeight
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
            } else {
                // Inline group - layout elements horizontally in their original order
                var currentX = frame.minX + paddingLeft
                var lineHeight: CGFloat = 0
                var segmentIndex = 0

                // Calculate baseline for the line
                // We need to find the maximum text ascent (not including padding) among all elements
                var maxTextAscent: CGFloat = 0
                var tempSegmentIndex = 0
                var tempMergedIndex = mergedLayoutIndex
                var inTextSegment = false

                for child in group {
                    if isAtomicInlineElement(child.element) {
                        if inTextSegment && tempSegmentIndex < mergedTextLayouts.count {
                            let mergedLayout = mergedTextLayouts[tempMergedIndex]
                            tempMergedIndex += 1
                            tempSegmentIndex += 1

                            // Get baseline from first line of merged text
                            if !mergedLayout.lines.isEmpty {
                                var ascent: CGFloat = 0
                                CTLineGetTypographicBounds(mergedLayout.lines[0], &ascent, nil, nil)
                                maxTextAscent = max(maxTextAscent, ascent)
                            }
                            inTextSegment = false
                        }

                        // InlineBlock or Attachment: get its internal text ascent (not including padding)
                        let textAscent = getTextAscent(for: child, contentWidth: contentWidth)
                        maxTextAscent = max(maxTextAscent, textAscent)
                    } else {
                        inTextSegment = true
                    }
                }

                // Handle remaining text segment
                if inTextSegment && tempSegmentIndex < mergedTextLayouts.count {
                    let mergedLayout = mergedTextLayouts[tempMergedIndex]
                    if !mergedLayout.lines.isEmpty {
                        var ascent: CGFloat = 0
                        CTLineGetTypographicBounds(mergedLayout.lines[0], &ascent, nil, nil)
                        maxTextAscent = max(maxTextAscent, ascent)
                    }
                }

                // Track current text segment
                var textSegmentLayouts: [Layout] = []

                for child in group {
                    if isAtomicInlineElement(child.element) {
                        // Before laying out InlineBlock, finish any pending text segment
                        if !textSegmentLayouts.isEmpty && segmentIndex < mergedTextLayouts.count {
                            let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                            mergedLayoutIndex += 1
                            segmentIndex += 1

                            // Calculate text baseline offset
                            var textAscent: CGFloat = 0
                            if !mergedLayout.lines.isEmpty {
                                CTLineGetTypographicBounds(mergedLayout.lines[0], &textAscent, nil, nil)
                            }
                            let textBaselineOffset = maxTextAscent - textAscent

                            for textChild in textSegmentLayouts {
                                setMergedLayoutFrame(for: textChild, frame: CGRect(
                                    x: currentX,
                                    y: currentY + textBaselineOffset,
                                    width: mergedLayout.size.width,
                                    height: mergedLayout.size.height
                                ), mergedSize: mergedLayout.size)
                            }

                            currentX += mergedLayout.size.width
                            lineHeight = max(lineHeight, mergedLayout.size.height + textBaselineOffset)
                            textSegmentLayouts.removeAll()
                        }

                        // Layout InlineBlockElement or AttachmentElement with baseline alignment
                        let childTextAscent = getTextAscent(for: child, contentWidth: contentWidth)
                        let paddingTop = child.resolvedStyle.paddingTop ?? 0
                        // The baseline offset is: where the common baseline should be - where this element's text baseline is
                        let elementBaselineOffset = maxTextAscent - (paddingTop + childTextAscent)

                        let childSize = child.calculateSize(availableWidth: contentWidth)

                        child.frame = CGRect(
                            x: currentX,
                            y: currentY + elementBaselineOffset,
                            width: childSize.width,
                            height: childSize.height
                        )

                        child.performLayout(availableSize: childSize)

                        currentX += childSize.width
                        lineHeight = max(lineHeight, childSize.height + elementBaselineOffset)
                    } else {
                        // Text element - add to current segment
                        textSegmentLayouts.append(child)
                    }
                }

                // Finish any remaining text segment
                if !textSegmentLayouts.isEmpty && segmentIndex < mergedTextLayouts.count {
                    let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                    mergedLayoutIndex += 1

                    // Calculate text baseline offset
                    var textAscent: CGFloat = 0
                    if !mergedLayout.lines.isEmpty {
                        CTLineGetTypographicBounds(mergedLayout.lines[0], &textAscent, nil, nil)
                    }
                    let textBaselineOffset = maxTextAscent - textAscent

                    for textChild in textSegmentLayouts {
                        setMergedLayoutFrame(for: textChild, frame: CGRect(
                            x: currentX,
                            y: currentY + textBaselineOffset,
                            width: mergedLayout.size.width,
                            height: mergedLayout.size.height
                        ), mergedSize: mergedLayout.size)
                    }

                    lineHeight = max(lineHeight, mergedLayout.size.height + textBaselineOffset)
                }

                currentY += lineHeight
            }
        }
    }

    /// Group consecutive inline children together, separate block children
    private func groupChildren() -> [[Layout]] {
        var groups: [[Layout]] = []
        var currentInlineGroup: [Layout] = []

        for child in children {
            if isInlineElement(child.element) || isAtomicInlineElement(child.element) {
                // Add all inline-level elements (text and InlineBlock) to current group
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

    /// Check if an element should be treated as inline (flows with text)
    private func isInlineElement(_ element: Element) -> Bool {
        // TextElement and InlineElement flow inline with text
        // AttachmentElement and InlineBlockElement are atomic inline (not merged with text)
        return element is TextElement || element is InlineElement
    }

    /// Check if an element is an atomic inline element (inline-block, attachment)
    private func isAtomicInlineElement(_ element: Element) -> Bool {
        return element is InlineBlockElement || element is AttachmentElement
    }

    /// Create merged text layouts for inline groups
    /// InlineBlockElements split text into separate merged segments
    private func createMergedTextLayouts(contentWidth: CGFloat) -> [MergedTextLayout] {
        var layouts: [MergedTextLayout] = []

        for group in layoutGroups {
            // Only process inline groups that contain text elements
            let hasTextElements = group.contains { isInlineElement($0.element) }
            if !hasTextElements {
                continue
            }

            // Split group into text segments separated by InlineBlockElements
            var textSegments: [[Layout]] = []
            var currentSegment: [Layout] = []

            for layout in group {
                if isAtomicInlineElement(layout.element) {
                    // InlineBlockElement breaks the text flow
                    if !currentSegment.isEmpty {
                        textSegments.append(currentSegment)
                        currentSegment = []
                    }
                } else {
                    // Text element
                    currentSegment.append(layout)
                }
            }

            // Add final segment
            if !currentSegment.isEmpty {
                textSegments.append(currentSegment)
            }

            // Create merged layout for each text segment
            for segment in textSegments {
                let mergedAttrString = NSMutableAttributedString()
                var textLayoutMapping: [(range: NSRange, layout: TextLayout)] = []

                for layout in segment {
                    collectTextLayouts(from: layout, into: &textLayoutMapping, mergedString: mergedAttrString)
                }

                // Skip empty segments
                if mergedAttrString.length == 0 {
                    continue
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

                // Calculate the actual width including trailing spaces
                // CTFramesetterSuggestFrameSizeWithConstraints may trim trailing spaces
                // so we need to use CTLineGetTypographicBounds for accurate width
                var maxWidth: CGFloat = 0
                for line in lines {
                    let lineWidth = CTLineGetTypographicBounds(line, nil, nil, nil)
                    maxWidth = max(maxWidth, CGFloat(lineWidth))
                }

                let size = CGSize(width: ceil(max(suggestedSize.width, maxWidth)), height: ceil(suggestedSize.height))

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

    /// Get the text ascent of an InlineBlock or Attachment
    /// Returns the pure text ascent (not including padding or full height)
    private func getTextAscent(for child: Layout, contentWidth: CGFloat) -> CGFloat {
        // For AttachmentElement, align its center to the text's x-height middle
        // Get the font from resolved style to calculate x-height
        if child.element is AttachmentElement {
            if let font = child.resolvedStyle.font ?? resolvedStyle.font {
                // The x-height middle is half of the x-height above the baseline
                // For center alignment, we want the attachment center at x-height/2
                // So the "text ascent" we return should position the attachment center there
                let attachmentHeight = child.calculateSize(availableWidth: contentWidth).height
                // Return the ascent value that will center the attachment at x-height/2
                // elementBaselineOffset = maxTextAscent - (paddingTop + childTextAscent)
                // We want: elementBaselineOffset + attachmentHeight/2 = maxTextAscent - font.xHeight/2
                // So: childTextAscent = attachmentHeight/2 + font.xHeight/2
                return attachmentHeight / 2 + font.xHeight / 2
            }
            return 0
        }

        guard let inlineBlockLayout = child as? InlineBlockLayout else {
            return 0
        }

        // First, ensure calculateSize is called to populate mergedTextLayouts
        _ = child.calculateSize(availableWidth: contentWidth)

        // Check if the InlineBlock has merged text layouts
        if !inlineBlockLayout.mergedTextLayouts.isEmpty {
            let firstMergedLayout = inlineBlockLayout.mergedTextLayouts[0]
            if !firstMergedLayout.lines.isEmpty {
                var ascent: CGFloat = 0
                CTLineGetTypographicBounds(firstMergedLayout.lines[0], &ascent, nil, nil)
                return ascent
            }
        }

        // Fallback: return 0 (no text baseline)
        return 0
    }
}

/// Helper struct to store merged text layout data
struct MergedTextLayout {
    let lines: [CTLine]
    let lineOrigins: [CGPoint]
    let size: CGSize
    let attributedString: NSAttributedString
}
