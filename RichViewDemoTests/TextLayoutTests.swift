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
        // Should provide CoreText data (CTLine, ascent, descent)
        let text = TextElement(text: "CoreText")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout

        // Get CoreText data
        let (ctLine, ascent, descent) = layout.getCoreTextData()

        XCTAssertNotNil(ctLine, "CTLine should be created")
        XCTAssertGreaterThan(ascent, 0, "Ascent should be positive")
        XCTAssertGreaterThan(descent, 0, "Descent should be positive")
    }

    func testTextLayout_AscentAndDescentValues() {
        // Ascent + descent should approximately equal height
        let text = TextElement(text: "Baseline")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: text))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! TextLayout
        let (_, ascent, descent) = layout.getCoreTextData()

        // Height should be close to ascent + descent (may include leading)
        let typographicHeight = ascent + descent
        XCTAssertEqual(layout.frame.height, typographicHeight, accuracy: 5, "Height should be close to ascent + descent")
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
}
