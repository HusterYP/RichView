//
//  RichView.swift
//  RichView
//
//  Created by RichView on 2025-11-08.
//

import UIKit

/// RichView is the main rich text rendering view
///
/// Usage:
/// ```swift
/// let richView = RichView()
/// richView.elementTree = myElementTree
/// let size = richView.layout(view.bounds.width)
/// richView.frame.size = size
/// ```
public final class RichView: UIView {

    /// The element tree to render
    public var elementTree: ElementTree? {
        didSet {
            // Remove all existing attachment views
            removeAllAttachmentViews()
            setNeedsLayout()
        }
    }

    /// Internal layout tree (calculated from element tree)
    private var layoutTree: LayoutTree?

    /// Internal render tree (created from layout tree)
    private var renderTree: RenderTree?

    /// The last calculated size
    private var cachedSize: CGSize = .zero

    /// Whether layout needs to be recalculated
    private var needsLayoutCalculation: Bool = true

    /// Cached attachment views to avoid recreating them
    private var attachmentViews: [UIView] = []

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        isOpaque = false
    }

    /// Perform layout calculation with given preferred width
    ///
    /// This method can be called on a background thread for off-main-thread layout.
    ///
    /// - Parameter preferWidth: The preferred width for layout
    /// - Returns: The calculated size needed to display the content
    public func layout(_ preferWidth: CGFloat) -> CGSize {
        guard let elementTree = elementTree else {
            cachedSize = .zero
            return .zero
        }

        // Create layout tree from element tree
        let layoutTree = LayoutTree(elementTree: elementTree)

        // Perform layout calculation
        let availableSize = CGSize(width: preferWidth, height: .greatestFiniteMagnitude)
        layoutTree.layout(availableSize: availableSize)

        // Get calculated size
        let size = layoutTree.root.frame.size

        // Create render tree from layout tree
        let renderTree = RenderTree(layoutTree: layoutTree)

        // Cache the results
        self.layoutTree = layoutTree
        self.renderTree = renderTree
        self.cachedSize = size
        self.needsLayoutCalculation = false

        // Trigger redraw on main thread
        DispatchQueue.main.async { [weak self] in
            self?.setNeedsDisplay()
            self?.updateAttachmentViews()
        }

        return size
    }

    /// Update attachment views based on layout tree
    private func updateAttachmentViews() {
        guard let layoutTree = layoutTree else { return }

        // Remove all existing attachment views
        removeAllAttachmentViews()

        // Collect all attachment layouts and add their views
        collectAndAddAttachmentViews(from: layoutTree.root)
    }

    /// Recursively collect attachment views from layout tree
    private func collectAndAddAttachmentViews(from layout: Layout) {
        if let attachmentLayout = layout as? AttachmentLayout {
            let attachmentElement = attachmentLayout.element as! AttachmentElement

            if let viewAttachment = attachmentElement.content as? ViewAttachment {
                let view = viewAttachment.view

                // Convert frame from flipped CoreText coordinates to UIKit coordinates
                // CoreText uses bottom-left origin, UIKit uses top-left
                let flippedY = bounds.height - attachmentLayout.frame.maxY
                let viewFrame = CGRect(
                    x: attachmentLayout.frame.minX,
                    y: flippedY,
                    width: attachmentLayout.frame.width,
                    height: attachmentLayout.frame.height
                )

                view.frame = viewFrame
                addSubview(view)
                attachmentViews.append(view)
            }
        }

        // Recursively process children
        for child in layout.children {
            collectAndAddAttachmentViews(from: child)
        }
    }

    /// Remove all attachment views
    private func removeAllAttachmentViews() {
        for view in attachmentViews {
            view.removeFromSuperview()
        }
        attachmentViews.removeAll()
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        // Perform layout if needed
        if needsLayoutCalculation {
            _ = layout(bounds.width)
        }
    }

    public override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext(),
              let renderTree = renderTree else { return }

        // CoreText uses bottom-left origin, UIKit uses top-left origin
        // Flip the coordinate system
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1.0, y: -1.0)

        // Render the tree
        renderTree.render(in: context)
    }

    public override var intrinsicContentSize: CGSize {
        return cachedSize
    }

    public override func sizeThatFits(_ size: CGSize) -> CGSize {
        return layout(size.width)
    }

    public override func setNeedsLayout() {
        super.setNeedsLayout()
        needsLayoutCalculation = true
    }
}
