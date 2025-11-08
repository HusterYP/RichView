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

    private let ctLine: CTLine
    private let ascent: CGFloat
    private let descent: CGFloat

    public init(frame: CGRect, resolvedStyle: Style, ctLine: CTLine, ascent: CGFloat, descent: CGFloat) {
        self.ctLine = ctLine
        self.ascent = ascent
        self.descent = descent
        super.init(frame: frame, resolvedStyle: resolvedStyle)
    }

    public override func render(in context: CGContext) {
        context.saveGState()

        // Set text position (baseline position)
        // CoreText uses baseline as reference point
        let baselineY = frame.minY + ascent

        context.textPosition = CGPoint(x: frame.minX, y: baselineY)

        // Draw the line
        CTLineDraw(ctLine, context)

        context.restoreGState()
    }
}
