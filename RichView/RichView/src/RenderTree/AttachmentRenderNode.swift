//
//  AttachmentRenderNode.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Render node for attachments (images, custom views)
public final class AttachmentRenderNode: LeafRenderNode {

    private let attachment: AttachmentContent

    public init(frame: CGRect, resolvedStyle: Style, attachment: AttachmentContent) {
        self.attachment = attachment
        super.init(frame: frame, resolvedStyle: resolvedStyle)
    }

    public override func render(in context: CGContext, containerHeight: CGFloat) {
        // For image attachments, render the image
        if let imageAttachment = attachment as? ImageAttachment {
            context.saveGState()

            // CoreText coordinate system: flip back to draw image correctly
            context.translateBy(x: 0, y: frame.maxY)
            context.scaleBy(x: 1.0, y: -1.0)

            let imageRect = CGRect(x: frame.minX, y: 0, width: frame.width, height: frame.height)
            context.draw(imageAttachment.image.cgImage!, in: imageRect)

            context.restoreGState()
        }

        // For view attachments, positioning is handled externally
        // The view's frame should be set by RichView
    }
}
