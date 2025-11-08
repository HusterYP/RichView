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

    private var ctLine: CTLine?
    private var attributedString: NSAttributedString?

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // Create attributed string from text and resolved style
        let attrString = createAttributedString()
        self.attributedString = attrString

        // Create CTLine for single-line text
        let line = CTLineCreateWithAttributedString(attrString)
        self.ctLine = line

        // Get typographic bounds
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)

        let height = ascent + descent + leading

        return CGSize(width: CGFloat(width), height: height)
    }

    public override func render(in context: CGContext) {
        guard let line = ctLine else { return }

        context.saveGState()

        // Set text position (baseline position)
        // CoreText uses baseline as reference point
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        CTLineGetTypographicBounds(line, &ascent, &descent, nil)

        let baselineY = frame.minY + ascent

        context.textPosition = CGPoint(x: frame.minX, y: baselineY)

        // Draw the line
        CTLineDraw(line, context)

        context.restoreGState()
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
