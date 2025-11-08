//
//  AttachmentElement.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Protocol for custom attachment content
public protocol AttachmentContent {
    /// The view to display for this attachment
    var view: UIView { get }

    /// The intrinsic size of the attachment
    var size: CGSize { get }
}

/// Attachment element for embedding custom content (images, custom views, etc.)
///
/// Attachment elements:
/// - Are leaf nodes (cannot contain children)
/// - Can embed arbitrary UIViews or content
/// - Flow inline with text
/// - Can specify explicit size or use intrinsic size
/// - Useful for images, icons, custom widgets, etc.
public final class AttachmentElement: LeafElement {

    /// The attachment content
    public var content: AttachmentContent

    /// Initialize with attachment content and optional style
    /// - Parameters:
    ///   - content: The attachment content to display
    ///   - style: The style for this attachment element
    public init(content: AttachmentContent, style: Style = Style()) {
        self.content = content
        super.init(style: style)
    }

    public override func accept<V: ElementVisitor>(_ visitor: V) -> V.Result {
        return visitor.visit(attachment: self)
    }
}

// MARK: - Convenience Builder Methods

public extension AttachmentElement {

    /// Configure style using a closure
    /// - Parameter configuration: Closure to configure the style
    /// - Returns: Self for chaining
    @discardableResult
    func configureStyle(_ configuration: (Style) -> Void) -> AttachmentElement {
        configuration(style)
        return self
    }
}

// MARK: - Built-in Attachment Types

/// Image attachment content
public struct ImageAttachment: AttachmentContent {

    public let image: UIImage
    public let size: CGSize

    private let imageView: UIImageView

    public var view: UIView {
        return imageView
    }

    /// Initialize with an image
    /// - Parameters:
    ///   - image: The image to display
    ///   - size: The size to display the image (defaults to image size)
    public init(image: UIImage, size: CGSize? = nil) {
        self.image = image
        self.size = size ?? image.size

        self.imageView = UIImageView(image: image)
        self.imageView.contentMode = .scaleAspectFit
        self.imageView.frame.size = self.size
    }
}

/// Custom view attachment content
public struct ViewAttachment: AttachmentContent {

    public let view: UIView
    public let size: CGSize

    /// Initialize with a custom view
    /// - Parameters:
    ///   - view: The custom view to display
    ///   - size: The size of the view
    public init(view: UIView, size: CGSize) {
        self.view = view
        self.size = size
        view.frame.size = size
    }
}
