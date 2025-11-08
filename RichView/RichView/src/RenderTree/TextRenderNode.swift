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

    public override func render(in context: CGContext, containerHeight: CGFloat) {
        context.saveGState()

        // Set text position (baseline position)
        //
        // COORDINATE SYSTEM TRANSFORMATION:
        // Layout calculates frame in UIKit coordinates (origin top-left, Y down)
        // RichView.draw() applies transformation:
        //   context.translateBy(x: 0, y: bounds.height)
        //   context.scaleBy(x: 1.0, y: -1.0)
        // Combined effect: user point (x, y) → device point (x, bounds.height - y)
        //
        // To position baseline correctly:
        // - In UIKit coords: baseline is at frame.minY + ascent
        // - To draw at this device-Y position, we need user-Y where:
        //   containerHeight - user-Y = frame.minY + ascent
        // - Therefore: user-Y = containerHeight - frame.minY - ascent
        let baselineY = containerHeight - frame.minY - ascent

        context.textPosition = CGPoint(x: frame.minX, y: baselineY)

        // Draw the line
        CTLineDraw(ctLine, context)

        context.restoreGState()
    }
}
