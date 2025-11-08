//
//  AttachmentLayoutTests.swift
//  RichViewDemoTests
//
//  Unit tests for AttachmentLayout calculations
//

import XCTest
@testable import RichViewDemo
import RichView

class AttachmentLayoutTests: XCTestCase {

    // MARK: - Image Attachment Tests

    func testAttachmentLayout_ImageAttachmentSize() {
        // Image attachment should use image size
        let image = UIImage(systemName: "star.fill")!
        let imageAttachment = ImageAttachment(image: image, size: CGSize(width: 50, height: 50))

        let attachment = AttachmentElement(content: imageAttachment)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: attachment))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! AttachmentLayout

        XCTAssertEqual(layout.frame.width, 50, "Attachment width should match image size")
        XCTAssertEqual(layout.frame.height, 50, "Attachment height should match image size")
    }

    func testAttachmentLayout_ImageAttachmentDifferentSizes() {
        // Test different image sizes
        let image = UIImage(systemName: "circle.fill")!

        let smallAttachment = ImageAttachment(image: image, size: CGSize(width: 20, height: 20))
        let largeAttachment = ImageAttachment(image: image, size: CGSize(width: 100, height: 80))

        let smallElement = AttachmentElement(content: smallAttachment)
        let largeElement = AttachmentElement(content: largeAttachment)

        let layoutTree1 = LayoutTree(elementTree: ElementTree(root: smallElement))
        layoutTree1.layout(availableSize: CGSize(width: 300, height: 600))

        let layoutTree2 = LayoutTree(elementTree: ElementTree(root: largeElement))
        layoutTree2.layout(availableSize: CGSize(width: 300, height: 600))

        let layout1 = layoutTree1.root as! AttachmentLayout
        let layout2 = layoutTree2.root as! AttachmentLayout

        XCTAssertEqual(layout1.frame.size, CGSize(width: 20, height: 20), "Small attachment should be 20x20")
        XCTAssertEqual(layout2.frame.size, CGSize(width: 100, height: 80), "Large attachment should be 100x80")
    }

    // MARK: - View Attachment Tests

    func testAttachmentLayout_ViewAttachmentSize() {
        // View attachment should use view size
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
        let viewAttachment = ViewAttachment(view: view, size: CGSize(width: 60, height: 40))

        let attachment = AttachmentElement(content: viewAttachment)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: attachment))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! AttachmentLayout

        XCTAssertEqual(layout.frame.width, 60, "Attachment width should match view size")
        XCTAssertEqual(layout.frame.height, 40, "Attachment height should match view size")
    }

    func testAttachmentLayout_CustomViewSize() {
        // Test custom view with specific size
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 120, height: 44))
        button.setTitle("Click Me", for: .normal)

        let viewAttachment = ViewAttachment(view: button, size: CGSize(width: 120, height: 44))
        let attachment = AttachmentElement(content: viewAttachment)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: attachment))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! AttachmentLayout

        XCTAssertEqual(layout.frame.size, CGSize(width: 120, height: 44), "Custom view size should be used")
    }

    // MARK: - Integration with Containers Tests

    func testAttachmentLayout_InBlockContainer() {
        // Attachment inside a block container
        let image = UIImage(systemName: "heart.fill")!
        let imageAttachment = ImageAttachment(image: image, size: CGSize(width: 30, height: 30))
        let attachment = AttachmentElement(content: imageAttachment)

        let block = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
                style.paddingLeft = 15
            }
            .with(children: [attachment])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let attachmentLayout = blockLayout.children[0] as! AttachmentLayout

        // Attachment should be positioned at padding
        XCTAssertEqual(attachmentLayout.frame.origin.x, 15, "Attachment x should be at paddingLeft")
        XCTAssertEqual(attachmentLayout.frame.origin.y, 10, "Attachment y should be at paddingTop")
        XCTAssertEqual(attachmentLayout.frame.size, CGSize(width: 30, height: 30), "Attachment size should be 30x30")
    }

    func testAttachmentLayout_InInlineContainer() {
        // Attachment flowing inline with text
        let text = TextElement(text: "Icon: ")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let image = UIImage(systemName: "star")!
        let imageAttachment = ImageAttachment(image: image, size: CGSize(width: 20, height: 20))
        let attachment = AttachmentElement(content: imageAttachment)

        let inline = InlineElement()
            .with(children: [text, attachment])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let inlineLayout = layoutTree.root as! InlineLayout
        let textLayout = inlineLayout.children[0]
        let attachmentLayout = inlineLayout.children[1] as! AttachmentLayout

        // Attachment should flow after text
        XCTAssertGreaterThan(attachmentLayout.frame.origin.x, textLayout.frame.maxX - 1, "Attachment should be after text")
        XCTAssertEqual(attachmentLayout.frame.width, 20, "Attachment width should be 20")
    }

    func testAttachmentLayout_WithMargins() {
        // Attachment with margins
        let image = UIImage(systemName: "circle")!
        let imageAttachment = ImageAttachment(image: image, size: CGSize(width: 40, height: 40))

        let attachment = AttachmentElement(content: imageAttachment)
            .configureStyle { style in
                style.marginTop = 10
                style.marginLeft = 15
                style.marginRight = 12
                style.marginBottom = 8
            }

        let block = BlockElement()
            .with(children: [attachment])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let attachmentLayout = blockLayout.children[0] as! AttachmentLayout

        // Attachment position should account for margins
        XCTAssertEqual(attachmentLayout.frame.origin.x, 15, "Attachment x should include marginLeft")
        XCTAssertEqual(attachmentLayout.frame.origin.y, 10, "Attachment y should include marginTop")

        // Block height should include margins
        let expectedHeight: CGFloat = 10 + 40 + 8 // marginTop + height + marginBottom
        XCTAssertEqual(blockLayout.frame.height, expectedHeight, "Block height should include attachment margins")
    }

    // MARK: - Multiple Attachments Tests

    func testAttachmentLayout_MultipleAttachmentsInline() {
        // Multiple attachments in inline flow
        let image1 = UIImage(systemName: "1.circle")!
        let image2 = UIImage(systemName: "2.circle")!
        let image3 = UIImage(systemName: "3.circle")!

        let attachment1 = AttachmentElement(content: ImageAttachment(image: image1, size: CGSize(width: 25, height: 25)))
        let attachment2 = AttachmentElement(content: ImageAttachment(image: image2, size: CGSize(width: 25, height: 25)))
        let attachment3 = AttachmentElement(content: ImageAttachment(image: image3, size: CGSize(width: 25, height: 25)))

        let inline = InlineElement()
            .with(children: [attachment1, attachment2, attachment3])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let inlineLayout = layoutTree.root as! InlineLayout
        let layout1 = inlineLayout.children[0]
        let layout2 = inlineLayout.children[1]
        let layout3 = inlineLayout.children[2]

        // All should be on same line
        XCTAssertEqual(layout1.frame.origin.y, 0, "First attachment on line 0")
        XCTAssertEqual(layout2.frame.origin.y, 0, "Second attachment on same line")
        XCTAssertEqual(layout3.frame.origin.y, 0, "Third attachment on same line")

        // Should be in horizontal sequence
        XCTAssertGreaterThan(layout2.frame.origin.x, layout1.frame.maxX - 1, "Second after first")
        XCTAssertGreaterThan(layout3.frame.origin.x, layout2.frame.maxX - 1, "Third after second")
    }

    // MARK: - Edge Cases

    func testAttachmentLayout_ZeroSizeAttachment() {
        // Attachment with zero size
        let image = UIImage(systemName: "circle")!
        let imageAttachment = ImageAttachment(image: image, size: CGSize.zero)

        let attachment = AttachmentElement(content: imageAttachment)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: attachment))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! AttachmentLayout

        XCTAssertEqual(layout.frame.width, 0, "Zero-size attachment width should be 0")
        XCTAssertEqual(layout.frame.height, 0, "Zero-size attachment height should be 0")
    }

    func testAttachmentLayout_LargeAttachment() {
        // Very large attachment
        let image = UIImage(systemName: "photo")!
        let imageAttachment = ImageAttachment(image: image, size: CGSize(width: 500, height: 400))

        let attachment = AttachmentElement(content: imageAttachment)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: attachment))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! AttachmentLayout

        // Should use intrinsic size even if larger than available
        XCTAssertEqual(layout.frame.width, 500, "Large attachment should keep its width")
        XCTAssertEqual(layout.frame.height, 400, "Large attachment should keep its height")
    }
}
