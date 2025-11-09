//
//  TextLayout.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// Text layout using CoreText
///
/// Uses CoreText API to:
/// - Measure text size
/// - Break text into lines
/// - Render text with proper typography
public final class TextLayout: LeafLayout {

    private var textElement: TextElement {
        return element as! TextElement
    }

    private var ctLines: [CTLine] = []
    private var lineOrigins: [CGPoint] = []
    private var attributedString: NSAttributedString?
    private var calculatedSize: CGSize = .zero
    private var useMergedLayout: Bool = false

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // If already using merged layout from BlockLayout, return cached size
        if useMergedLayout {
            return calculatedSize
        }

        // Create attributed string from text and resolved style
        let attrString = createAttributedString()
        self.attributedString = attrString

        // Use CTFramesetter for multi-line text layout
        let framesetter = CTFramesetterCreateWithAttributedString(attrString)

        // Calculate the size needed for the text with given width constraint
        let constraints = CGSize(width: availableWidth, height: .greatestFiniteMagnitude)
        let suggestedSize = CTFramesetterSuggestFrameSizeWithConstraints(
            framesetter,
            CFRangeMake(0, attrString.length),
            nil,
            constraints,
            nil
        )

        // Create a path for the text frame
        let path = CGPath(rect: CGRect(origin: .zero, size: suggestedSize), transform: nil)
        let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, attrString.length), path, nil)

        // Get lines and their origins
        guard let lines = CTFrameGetLines(frame) as? [CTLine] else {
            calculatedSize = .zero
            return .zero
        }

        self.ctLines = lines

        // Get line origins
        var origins = [CGPoint](repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), &origins)
        self.lineOrigins = origins

        // Calculate the actual width including trailing spaces
        // CTFramesetterSuggestFrameSizeWithConstraints may trim trailing spaces
        // so we need to use CTLineGetTypographicBounds for accurate width
        var maxWidth: CGFloat = 0
        for line in lines {
            let lineWidth = CTLineGetTypographicBounds(line, nil, nil, nil)
            maxWidth = max(maxWidth, CGFloat(lineWidth))
        }

        // Store the calculated size
        self.calculatedSize = CGSize(
            width: ceil(max(suggestedSize.width, maxWidth)),
            height: ceil(suggestedSize.height)
        )

        return calculatedSize
    }

    /// Set merged layout data from BlockLayout for inline text flow
    /// - Parameters:
    ///   - lines: The merged CTLines
    ///   - lineOrigins: Line origin points
    ///   - size: Total size of merged layout
    public func setMergedLayoutData(lines: [CTLine], lineOrigins: [CGPoint], size: CGSize) {
        self.ctLines = lines
        self.lineOrigins = lineOrigins
        self.calculatedSize = size
        self.useMergedLayout = true
    }

    /// Get CoreText data for rendering
    /// - Returns: (lines, lineOrigins, totalSize)
    public func getCoreTextData() -> ([CTLine], [CGPoint], CGSize) {
        return (ctLines, lineOrigins, calculatedSize)
    }

    /// Create NSAttributedString from text and resolved style
    private func createAttributedString() -> NSAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [:]

        // Font
        if let font = resolvedStyle.font {
            attributes[.font] = font
        }

        // Color
        if let color = resolvedStyle.color {
            attributes[.foregroundColor] = color
        }

        // Text decoration (underline, line-through)
        if let textDecoration = resolvedStyle.textDecoration {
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
        if let fontStyle = resolvedStyle.fontStyle, fontStyle == .italic {
            if let currentFont = attributes[.font] as? UIFont {
                // Get italic version of font
                let fontDescriptor = currentFont.fontDescriptor.withSymbolicTraits(.traitItalic)
                if let descriptor = fontDescriptor {
                    attributes[.font] = UIFont(descriptor: descriptor, size: currentFont.pointSize)
                }
            }
        }

        return NSAttributedString(string: textElement.text, attributes: attributes)
    }
}
