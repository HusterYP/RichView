//
//  Style.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// Text decoration styles
public enum TextDecoration {
    case none
    case underline
    case lineThrough
}

/// Font style types
public enum FontStyle {
    case normal
    case italic
}

/// Style class representing CSS-like styling properties for elements
public class Style {

    // MARK: - Layout Properties

    /// Width of the element
    public var width: CGFloat?

    /// Height of the element
    public var height: CGFloat?

    /// Minimum width
    public var minWidth: CGFloat?

    /// Minimum height
    public var minHeight: CGFloat?

    /// Maximum width
    public var maxWidth: CGFloat?

    /// Maximum height
    public var maxHeight: CGFloat?

    // MARK: - Margin Properties

    /// Top margin
    public var marginTop: CGFloat?

    /// Right margin
    public var marginRight: CGFloat?

    /// Bottom margin
    public var marginBottom: CGFloat?

    /// Left margin
    public var marginLeft: CGFloat?

    // MARK: - Padding Properties

    /// Top padding
    public var paddingTop: CGFloat?

    /// Right padding
    public var paddingRight: CGFloat?

    /// Bottom padding
    public var paddingBottom: CGFloat?

    /// Left padding
    public var paddingLeft: CGFloat?

    // MARK: - Text Properties (Inheritable)

    /// Font for text rendering
    public var font: UIFont?

    /// Foreground color (text color)
    public var color: UIColor?

    /// Text decoration (underline, line-through)
    public var textDecoration: TextDecoration?

    /// Font style (normal, italic)
    public var fontStyle: FontStyle?

    // MARK: - Visual Properties

    /// Background color
    public var backgroundColor: UIColor?

    /// Border width
    public var borderWidth: CGFloat?

    /// Border color
    public var borderColor: UIColor?

    /// Corner radius
    public var cornerRadius: CGFloat?

    // MARK: - Initialization

    public init() {}

    // MARK: - Inheritance

    /// Properties that can be inherited from parent elements (following CSS inheritance rules)
    private static let inheritableProperties: Set<String> = [
        "font",
        "color",
        "textDecoration",
        "fontStyle"
    ]

    /// Merge this style with parent style, inheriting inheritable properties
    /// - Parameter parentStyle: The parent element's style
    /// - Returns: A new Style with inherited properties filled in
    public func resolved(withParent parentStyle: Style?) -> Style {
        guard let parent = parentStyle else {
            return self
        }

        let resolved = Style()

        // Copy all properties from self first
        resolved.width = self.width
        resolved.height = self.height
        resolved.minWidth = self.minWidth
        resolved.minHeight = self.minHeight
        resolved.maxWidth = self.maxWidth
        resolved.maxHeight = self.maxHeight

        resolved.marginTop = self.marginTop
        resolved.marginRight = self.marginRight
        resolved.marginBottom = self.marginBottom
        resolved.marginLeft = self.marginLeft

        resolved.paddingTop = self.paddingTop
        resolved.paddingRight = self.paddingRight
        resolved.paddingBottom = self.paddingBottom
        resolved.paddingLeft = self.paddingLeft

        resolved.backgroundColor = self.backgroundColor
        resolved.borderWidth = self.borderWidth
        resolved.borderColor = self.borderColor
        resolved.cornerRadius = self.cornerRadius

        // Inherit inheritable properties if not set
        resolved.font = self.font ?? parent.font
        resolved.color = self.color ?? parent.color
        resolved.textDecoration = self.textDecoration ?? parent.textDecoration
        resolved.fontStyle = self.fontStyle ?? parent.fontStyle

        return resolved
    }

    // MARK: - Convenience Methods

    /// Set all margins at once
    public func margin(_ value: CGFloat) {
        marginTop = value
        marginRight = value
        marginBottom = value
        marginLeft = value
    }

    /// Set all paddings at once
    public func padding(_ value: CGFloat) {
        paddingTop = value
        paddingRight = value
        paddingBottom = value
        paddingLeft = value
    }

    /// Get total horizontal margin
    public var horizontalMargin: CGFloat {
        return (marginLeft ?? 0) + (marginRight ?? 0)
    }

    /// Get total vertical margin
    public var verticalMargin: CGFloat {
        return (marginTop ?? 0) + (marginBottom ?? 0)
    }

    /// Get total horizontal padding
    public var horizontalPadding: CGFloat {
        return (paddingLeft ?? 0) + (paddingRight ?? 0)
    }

    /// Get total vertical padding
    public var verticalPadding: CGFloat {
        return (paddingTop ?? 0) + (paddingBottom ?? 0)
    }
}
