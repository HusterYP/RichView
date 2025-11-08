//
//  ViewController.swift
//  RichViewDemo
//
//  Created by 袁平 on 11/2/25.
//

import UIKit
import RichView

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Example: Create an ElementTree with rich text structure
        demoElementTree()

        // Example: Create and render LayoutTree
        demoLayoutTree()
    }

    // MARK: - ElementTree Demo

    func demoElementTree() {
        // Create the element tree
        let tree = createSampleTree()

        // Print the tree structure
        print(tree.description)

        // Print statistics
        print("\nTree Statistics:")
        print("Total elements: \(tree.elementCount)")
        print("Tree depth: \(tree.depth)")
        print("Text content: \(tree.textContent())")

        // Query examples
        print("\nAll text elements:")
        tree.allTextElements().forEach { element in
            print("  - \"\(element.text)\" (color: \(element.resolvedStyle.color?.description ?? "nil"))")
        }
    }

    // MARK: - LayoutTree Demo

    func demoLayoutTree() {
        // Create an ElementTree
        let elementTree = createSampleTree()

        // Create LayoutTree from ElementTree
        let layoutTree = LayoutTree(elementTree: elementTree)

        // Calculate layout with available width
        let availableSize = CGSize(width: view.bounds.width, height: .greatestFiniteMagnitude)
        layoutTree.layout(availableSize: availableSize)

        // Print layout tree structure
        print("\n\n=== LayoutTree Demo ===")
        print(layoutTree.description)

        // Create a custom view to render the layout
        let renderView = LayoutRenderView(layoutTree: layoutTree)
        renderView.frame = CGRect(x: 0, y: 100, width: view.bounds.width, height: 600)
        renderView.backgroundColor = .white
        view.addSubview(renderView)
    }

    func createSampleTree() -> ElementTree {
        // Create root style with default font
        let rootStyle = Style()
        rootStyle.font = UIFont.systemFont(ofSize: 16)
        rootStyle.color = .black
        rootStyle.padding(16)

        // Create root block
        let root = BlockElement(style: rootStyle)

        // First paragraph: "Hello world!"
        let paragraph1Style = Style()
        paragraph1Style.marginBottom = 12
        let paragraph1 = BlockElement(style: paragraph1Style)

        let text1 = TextElement(text: "Hello ")

        // Bold "world" using inline element
        let boldStyle = Style()
        boldStyle.font = UIFont.boldSystemFont(ofSize: 16)
        let boldInline = InlineElement(style: boldStyle)
        boldInline.addChild(TextElement(text: "world"))

        let text2 = TextElement(text: "!")

        paragraph1.addChild(text1)
        paragraph1.addChild(boldInline)
        paragraph1.addChild(text2)

        // Second paragraph: "This is colored text with underline."
        let paragraph2Style = Style()
        paragraph2Style.marginBottom = 12
        let paragraph2 = BlockElement(style: paragraph2Style)

        let text3 = TextElement(text: "This is ")

        // Colored and underlined text
        let coloredStyle = Style()
        coloredStyle.color = .systemBlue
        coloredStyle.textDecoration = .underline
        let coloredInline = InlineElement(style: coloredStyle)
        coloredInline.addChild(TextElement(text: "colored text"))

        let text4 = TextElement(text: " with underline.")

        paragraph2.addChild(text3)
        paragraph2.addChild(coloredInline)
        paragraph2.addChild(text4)

        // Third paragraph: Inline-block example with background
        let paragraph3Style = Style()
        paragraph3Style.marginBottom = 12
        let paragraph3 = BlockElement(style: paragraph3Style)

        let text5 = TextElement(text: "This has a ")

        // Inline-block with background and padding
        let inlineBlockStyle = Style()
        inlineBlockStyle.backgroundColor = .systemYellow
        inlineBlockStyle.padding(4)
        inlineBlockStyle.cornerRadius = 4
        let inlineBlock = InlineBlockElement(style: inlineBlockStyle)
        inlineBlock.addChild(TextElement(text: "highlighted"))

        let text6 = TextElement(text: " section.")

        paragraph3.addChild(text5)
        paragraph3.addChild(inlineBlock)
        paragraph3.addChild(text6)

        // Fourth paragraph: Example with image attachment
        let paragraph4Style = Style()
        paragraph4Style.marginBottom = 12
        let paragraph4 = BlockElement(style: paragraph4Style)

        let text7 = TextElement(text: "Here's an icon: ")

        // Create a simple colored view as attachment
        let attachmentView = UIView()
        attachmentView.backgroundColor = .systemRed
        let attachment = AttachmentElement(
            content: ViewAttachment(view: attachmentView, size: CGSize(width: 20, height: 20))
        )

        let text8 = TextElement(text: " inline with text.")

        paragraph4.addChild(text7)
        paragraph4.addChild(attachment)
        paragraph4.addChild(text8)

        // Add all paragraphs to root
        root.addChild(paragraph1)
        root.addChild(paragraph2)
        root.addChild(paragraph3)
        root.addChild(paragraph4)

        return ElementTree(root: root)
    }
}

// MARK: - Layout Render View

/// Custom view that renders a LayoutTree using CoreGraphics
class LayoutRenderView: UIView {

    let layoutTree: LayoutTree

    init(layoutTree: LayoutTree) {
        self.layoutTree = layoutTree
        super.init(frame: .zero)
        backgroundColor = .white
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        // CoreText uses a coordinate system where the origin is at the bottom-left
        // We need to flip it to match UIKit (top-left origin)
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1.0, y: -1.0)

        // Render the layout tree
        layoutTree.render(in: context)
    }
}

