//
//  TextRenderNode.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit
import CoreText

/// Render node for text using CoreText
public final class TextRenderNode: LeafRenderNode {

    private let ctLines: [CTLine]
    private let lineOrigins: [CGPoint]
    private let textSize: CGSize

    public init(frame: CGRect, resolvedStyle: Style, ctLines: [CTLine], lineOrigins: [CGPoint], textSize: CGSize) {
        self.ctLines = ctLines
        self.lineOrigins = lineOrigins
        self.textSize = textSize
        super.init(frame: frame, resolvedStyle: resolvedStyle)
    }

    public override func render(in context: CGContext, containerHeight: CGFloat) {
        context.saveGState()

        // Set text drawing mode
        context.setTextDrawingMode(.fill)

        // Render each line
        // lineOrigins are in CoreText coordinates (bottom-left origin, Y increases upward)
        // relative to the text frame. We need to convert these to our transformed coordinate system.
        //
        // COORDINATE SYSTEM:
        // 1. Layout: frame is in UIKit coords (top-left origin)
        // 2. RichView applies: translateBy(0, containerHeight) + scaleBy(1, -1)
        //    Result: user point (x, y) → device point (x, containerHeight - y)
        // 3. lineOrigins from CoreText are relative to text box with bottom-left origin
        //
        // To position each line:
        // - Line origin in CoreText: (lineOrigin.x, lineOrigin.y) from bottom-left of text box
        // - In UIKit coords: line is at (frame.minX + lineOrigin.x, frame.minY + (textSize.height - lineOrigin.y))
        // - After transform: user-Y = containerHeight - UIKit-Y

        for (index, line) in ctLines.enumerated() {
            let lineOrigin = lineOrigins[index]

            // CoreText lineOrigin.y is from bottom of text box, increasing upward
            // Convert to UIKit coordinate (from top of text box)
            let yInTextBox = textSize.height - lineOrigin.y

            // Position in container (UIKit coords)
            let uikitY = frame.minY + yInTextBox

            // Transform to user space for rendering
            let userY = containerHeight - uikitY
            let userX = frame.minX + lineOrigin.x

            context.textPosition = CGPoint(x: userX, y: userY)
            CTLineDraw(line, context)
        }

        context.restoreGState()
    }
}
