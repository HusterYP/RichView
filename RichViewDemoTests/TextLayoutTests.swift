//
//  TextLayoutTests.swift
//  RichViewDemoTests
//
//  Unit tests for TextLayout calculations using CoreText
//

import XCTest
@testable import RichViewDemo
import RichView
import CoreText

class TextLayoutTests: XCTestCase {

    // MARK: - Basic Size Calculation Tests

    func testTextLayout_BasicSize() {
        // Text should have size based on CoreText metrics
        let text = TextElement(text: "Hello")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        // Should have non-zero width and height
        XCTAssertGreaterThan(layout.frame.width, 0, "Text width should be greater than 0")
        XCTAssertGreaterThan(layout.frame.height, 0, "Text height should be greater than 0")
    }

    func testTextLayout_EmptyText() {
        // Empty text should have minimal size
        let text = TextElement(text: "")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        // Empty text should have zero or minimal width
        XCTAssertEqual(layout.frame.width, 0, accuracy: 1, "Empty text width should be near 0")
        // Height might still be font height
        XCTAssertGreaterThanOrEqual(layout.frame.height, 0, "Empty text height should be non-negative")
    }

    func testTextLayout_DifferentFontSizes() {
        // Larger font should produce larger size
        let text1 = TextElement(text: "Test")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 12)
            }

        let text2 = TextElement(text: "Test")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 24)
            }

        let layoutTree1 = LayoutTree(elementTree: ElementTree(root: text1))
        layoutTree1.layout(availableSize: CGSize(width: 300, height: 600))

        let layoutTree2 = LayoutTree(elementTree: ElementTree(root: text2))
        layoutTree2.layout(availableSize: CGSize(width: 300, height: 600))

        let layout1 = layoutTree1.root as! TextLayout
        let layout2 = layoutTree2.root as! TextLayout

        // Larger font should have larger dimensions
        XCTAssertGreaterThan(layout2.frame.height, layout1.frame.height, "24pt text should be taller than 12pt")
        XCTAssertGreaterThan(layout2.frame.width, layout1.frame.width, "24pt text should be wider than 12pt")
    }

    func testTextLayout_DifferentTextLengths() {
        // Longer text should be wider
        let shortText = TextElement(text: "Hi")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let longText = TextElement(text: "This is a much longer text")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree1 = LayoutTree(elementTree: ElementTree(root: shortText))
        layoutTree1.layout(availableSize: CGSize(width: 300, height: 600))

        let layoutTree2 = LayoutTree(elementTree: ElementTree(root: longText))
        layoutTree2.layout(availableSize: CGSize(width: 300, height: 600))

        let layout1 = layoutTree1.root as! TextLayout
        let layout2 = layoutTree2.root as! TextLayout

        XCTAssertGreaterThan(layout2.frame.width, layout1.frame.width, "Longer text should be wider")
        // Height should be similar (single line)
        XCTAssertEqual(layout1.frame.height, layout2.frame.height, accuracy: 2, "Single line height should be similar")
    }

    // MARK: - Font Style Tests

    func testTextLayout_BoldFont() {
        // Bold font should work correctly
        let text = TextElement(text: "Bold Text")
            .configureStyle { style in
                style.font = UIFont.boldSystemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertGreaterThan(layout.frame.width, 0, "Bold text should have width")
        XCTAssertGreaterThan(layout.frame.height, 0, "Bold text should have height")
    }

    func testTextLayout_ItalicFont() {
        // Italic font style should be applied
        let text = TextElement(text: "Italic Text")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
                style.fontStyle = .italic
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertGreaterThan(layout.frame.width, 0, "Italic text should have width")
        XCTAssertGreaterThan(layout.frame.height, 0, "Italic text should have height")

        // Verify italic style is in resolved style
        XCTAssertEqual(layout.resolvedStyle.fontStyle, .italic, "Should have italic font style")
    }

    // MARK: - Text Color Tests

    func testTextLayout_TextColor() {
        // Text color should be stored in resolved style
        let text = TextElement(text: "Colored")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
                style.color = .red
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertEqual(layout.resolvedStyle.color, .red, "Text color should be red")
    }

    // MARK: - Text Decoration Tests

    func testTextLayout_Underline() {
        // Underline decoration should be stored
        let text = TextElement(text: "Underlined")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
                style.textDecoration = .underline
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertEqual(layout.resolvedStyle.textDecoration, .underline, "Should have underline decoration")
    }

    func testTextLayout_Strikethrough() {
        // Strikethrough decoration should be stored
        let text = TextElement(text: "Strikethrough")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
                style.textDecoration = .lineThrough
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertEqual(layout.resolvedStyle.textDecoration, .lineThrough, "Should have strikethrough decoration")
    }

    // MARK: - CoreText Integration Tests

    func testTextLayout_CoreTextDataAvailable() {
        // Should provide CoreText data (CTLines, line origins, size)
        let text = TextElement(text: "CoreText")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        // Get CoreText data
        let (ctLines, lineOrigins, size) = layout.getCoreTextData()

        XCTAssertFalse(ctLines.isEmpty, "Should have at least one CTLine")
        XCTAssertEqual(ctLines.count, lineOrigins.count, "Lines and origins should match")
        XCTAssertGreaterThan(size.width, 0, "Size width should be positive")
        XCTAssertGreaterThan(size.height, 0, "Size height should be positive")
    }

    func testTextLayout_AscentAndDescentValues() {
        // For multi-line text, verify the layout calculates size correctly
        let text = TextElement(text: "Baseline")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout
        let (ctLines, _, size) = layout.getCoreTextData()

        // For single line text, should have one line
        XCTAssertEqual(ctLines.count, 1, "Single line text should have one CTLine")

        // Height should be positive and match the frame height
        XCTAssertGreaterThan(size.height, 0, "Text height should be positive")
        XCTAssertEqual(layout.frame.height, size.height, accuracy: 1, "Frame height should match calculated size")
    }

    // MARK: - Special Characters Tests

    func testTextLayout_SpecialCharacters() {
        // Should handle special characters (emoji, unicode)
        let text = TextElement(text: "Hello 👋 World")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertGreaterThan(layout.frame.width, 0, "Text with emoji should have width")
        XCTAssertGreaterThan(layout.frame.height, 0, "Text with emoji should have height")
    }

    func testTextLayout_MultibyteCharacters() {
        // Should handle multibyte characters (Chinese, Japanese, etc.)
        let text = TextElement(text: "你好世界")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        XCTAssertGreaterThan(layout.frame.width, 0, "Multibyte text should have width")
        XCTAssertGreaterThan(layout.frame.height, 0, "Multibyte text should have height")
    }

    // MARK: - Multi-line Text Tests

    func testTextLayout_MultiLineText() {
        // Long text should wrap into multiple lines when width is constrained
        let longText = "This is a very long text that should definitely wrap into multiple lines when the available width is limited to a small value"
        let text = TextElement(text: longText)
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 100, height: 600) // Narrow width
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout
        let (ctLines, _, _) = layout.getCoreTextData()

        // Should have multiple lines
        XCTAssertGreaterThan(ctLines.count, 1, "Long text with narrow width should wrap to multiple lines")
    }

    func testTextLayout_SingleLineVsMultiLine() {
        // Compare single line (wide) vs multi-line (narrow) layout
        let text = "Hello World This is a test"
        let element = TextElement(text: text)
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        // Wide layout - should be single line
        let layoutTree1 = LayoutTree(elementTree: ElementTree(root: element))
        layoutTree1.layout(availableSize: CGSize(width: 500, height: 600))
        let layout1 = layoutTree1.root as! TextLayout
        let (lines1, _, size1) = layout1.getCoreTextData()

        // Narrow layout - should be multiple lines
        let layoutTree2 = LayoutTree(elementTree: ElementTree(root: element))
        layoutTree2.layout(availableSize: CGSize(width: 100, height: 600))
        let layout2 = layoutTree2.root as! TextLayout
        let (lines2, _, size2) = layout2.getCoreTextData()

        XCTAssertEqual(lines1.count, 1, "Wide layout should be single line")
        XCTAssertGreaterThan(lines2.count, 1, "Narrow layout should be multiple lines")
        XCTAssertGreaterThan(size2.height, size1.height, "Multi-line should be taller")
        XCTAssertLessThan(size2.width, size1.width, "Multi-line should be narrower")
    }
}
