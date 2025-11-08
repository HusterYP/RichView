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

    /// Groups of children for layout - each group is either a single non-text child or merged text content
    private var layoutGroups: [[Layout]] = []

    /// Merged text layout for text groups (created on demand)
    private var mergedTextLayouts: [MergedTextLayout] = []

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // Inline elements are sized by their content
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingRight = resolvedStyle.paddingRight ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0
        let paddingBottom = resolvedStyle.paddingBottom ?? 0

        let contentWidth = availableWidth - paddingLeft - paddingRight

        // Group consecutive TextElements together
        layoutGroups = groupChildren()

        // Create merged text layouts for text groups
        mergedTextLayouts = createMergedTextLayouts(contentWidth: contentWidth)

        // Calculate total size from groups
        var maxWidth: CGFloat = 0
        var totalHeight: CGFloat = paddingTop + paddingBottom
        var mergedLayoutIndex = 0

        for group in layoutGroups {
            if group.count == 1 && !isTextElement(group[0].element) {
                // Single non-text child
                let child = group[0]
                let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
                let childMarginRight = child.resolvedStyle.marginRight ?? 0
                let childSize = child.calculateSize(availableWidth: contentWidth)

                maxWidth = max(maxWidth, childMarginLeft + childSize.width + childMarginRight)
                totalHeight = max(totalHeight, childSize.height + paddingTop + paddingBottom)
            } else {
                // Merged text group
                let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                mergedLayoutIndex += 1

                maxWidth = max(maxWidth, mergedLayout.size.width)
                totalHeight = max(totalHeight, mergedLayout.size.height + paddingTop + paddingBottom)
            }
        }

        return CGSize(width: maxWidth + paddingLeft + paddingRight, height: totalHeight)
    }

    public override func performLayout(availableSize: CGSize) {
        let paddingLeft = resolvedStyle.paddingLeft ?? 0
        let paddingTop = resolvedStyle.paddingTop ?? 0

        var currentY = frame.minY + paddingTop
        var mergedLayoutIndex = 0

        // Layout each group
        for group in layoutGroups {
            if group.count == 1 && !isTextElement(group[0].element) {
                // Single non-text child
                let child = group[0]
                let childMarginLeft = child.resolvedStyle.marginLeft ?? 0
                let childSize = child.calculateSize(availableWidth: availableSize.width)

                child.frame = CGRect(
                    x: frame.minX + paddingLeft + childMarginLeft,
                    y: currentY,
                    width: childSize.width,
                    height: childSize.height
                )

                child.performLayout(availableSize: childSize)
                currentY += childSize.height
            } else {
                // Merged text group - all texts share the same frame
                let mergedLayout = mergedTextLayouts[mergedLayoutIndex]
                mergedLayoutIndex += 1

                for child in group {
                    child.frame = CGRect(
                        x: frame.minX + paddingLeft,
                        y: currentY,
                        width: mergedLayout.size.width,
                        height: mergedLayout.size.height
                    )
                    child.performLayout(availableSize: mergedLayout.size)
                }

                currentY += mergedLayout.size.height
            }
        }
    }

    /// Group consecutive TextElements together
    private func groupChildren() -> [[Layout]] {
        var groups: [[Layout]] = []
        var currentTextGroup: [Layout] = []

        for child in children {
            if isTextElement(child.element) {
                // Add to current text group
                currentTextGroup.append(child)
            } else {
                // Non-text element - flush current text group if any
                if !currentTextGroup.isEmpty {
                    groups.append(currentTextGroup)
                    currentTextGroup = []
                }
                // Add non-text element as its own group
                groups.append([child])
            }
        }

        // Flush remaining text group
        if !currentTextGroup.isEmpty {
            groups.append(currentTextGroup)
        }

        return groups
    }

    /// Check if an element is a TextElement
    private func isTextElement(_ element: Element) -> Bool {
        return element is TextElement
    }

    /// Create merged text layouts for text groups
    private func createMergedTextLayouts(contentWidth: CGFloat) -> [MergedTextLayout] {
        var layouts: [MergedTextLayout] = []

        for group in layoutGroups {
            // Only process text groups
            if group.isEmpty || (group.count == 1 && !isTextElement(group[0].element)) {
                continue
            }

            // Merge all text elements in this group into one attributed string
            let mergedAttrString = NSMutableAttributedString()
            var textLayoutMapping: [(range: NSRange, layout: TextLayout)] = []

            for layout in group {
                guard let textLayout = layout as? TextLayout else { continue }

                let startLength = mergedAttrString.length

                // Get attributed string from text layout
                let textElement = layout.element as! TextElement
                let attrString = createAttributedString(for: textElement, style: layout.resolvedStyle)
                mergedAttrString.append(attrString)

                let range = NSRange(location: startLength, length: attrString.length)
                textLayoutMapping.append((range: range, layout: textLayout))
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
