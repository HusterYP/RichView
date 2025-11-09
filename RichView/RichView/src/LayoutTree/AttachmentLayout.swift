//
//  AttachmentLayout.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Attachment layout for custom content (images, views, etc.)
///
/// Attachments are embedded inline and sized by their content
public final class AttachmentLayout: LeafLayout {

    private var attachmentElement: AttachmentElement {
        return element as! AttachmentElement
    }

    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // Return the attachment's intrinsic size
        return attachmentElement.content.size
    }

    public override func render(in context: CGContext) {
    }
}
