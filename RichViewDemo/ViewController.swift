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

    // MARK: - RichView Demo

    func demoLayoutTree() {
        // Create an ElementTree
        let elementTree = createSampleTree()

        // Create RichView (the main rendering component)
        let richView = RichView()
        richView.elementTree = elementTree

        // Layout the rich view with available width
        let size = richView.layout(view.bounds.width)

        // Set frame
        richView.frame = CGRect(x: 0, y: 100, width: view.bounds.width, height: size.height)
        richView.backgroundColor = .white

        print("\n\n=== RichView Demo ===")
        print("Calculated size: \(size)")

        view.addSubview(richView)
    }

    func createSampleTreeV3() -> ElementTree {
        let rootStyle = Style()
        rootStyle.font = UIFont.systemFont(ofSize: 16)
        rootStyle.color = .black
        let root = BlockElement(style: rootStyle)

        let paragraph3Style = Style()
        paragraph3Style.marginBottom = 12
        let paragraph3 = BlockElement(style: paragraph3Style)

        let text5 = TextElement(text: "This has a ")

        // Inline-block with background and padding
        let inlineBlockStyle = Style()
        inlineBlockStyle.backgroundColor = .systemYellow
        inlineBlockStyle.padding(10)
        inlineBlockStyle.cornerRadius = 4
        let inlineBlock = InlineBlockElement(style: inlineBlockStyle)
        inlineBlock.addChild(TextElement(text: "highlighted"))

        let text6 = TextElement(text: " section.")

        paragraph3.addChild(text5)
        paragraph3.addChild(inlineBlock)
        paragraph3.addChild(text6)

        root.addChild(paragraph3)
        return ElementTree(root: root)
    }

    func createSampleTreeV2() -> ElementTree {
        let rootStyle = Style()
        rootStyle.font = UIFont.systemFont(ofSize: 20)
        rootStyle.color = .black
        let root = BlockElement(style: rootStyle)

        let paragraph1Style = Style()
        let paragraph1 = InlineBlockElement(style: paragraph1Style)

        let text1 = TextElement(text: "Hello ")

        let boldStyle = Style()
        boldStyle.font = UIFont.boldSystemFont(ofSize: 40)
        let boldInline = InlineBlockElement(style: boldStyle)
        boldInline.addChild(TextElement(text: "world "))

        let text2Style = Style()
        let text2 = TextElement(text: "!", style: text2Style)

        paragraph1.addChild(text1)
        paragraph1.addChild(boldInline)
        paragraph1.addChild(text2)

        root.addChild(paragraph1)
        return ElementTree(root: root)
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

