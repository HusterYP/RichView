//
//  InlineLayoutTests.swift
//  RichViewDemoTests
//
//  Unit tests for InlineLayout calculations including line-breaking
//

import XCTest
@testable import RichViewDemo
import RichView

class InlineLayoutTests: XCTestCase {

    // MARK: - Basic Size Tests

    func testInlineLayout_WidthFromSingleChild() {
        // Inline width should be sum of children widths (horizontal flow)
        let text = TextElement(text: "Hello")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .with(children: [text])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        // Width should be at least the text width
        XCTAssertGreaterThan(layout.frame.width, 0, "Inline should have width from text")
        XCTAssertLessThanOrEqual(layout.frame.width, 300, "Inline width should not exceed available width")
    }

    func testInlineLayout_HeightFromChildren() {
        // Inline height should be the max line height
        let text = TextElement(text: "Hello")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .with(children: [text])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        // Height should be based on font metrics
        XCTAssertGreaterThan(layout.frame.height, 0, "Inline should have height from text")
    }

    func testInlineLayout_EmptyInline() {
        // Empty inline should have minimal size
        let inline = InlineElement()

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        XCTAssertEqual(layout.frame.width, 0, "Empty inline width should be 0")
        XCTAssertEqual(layout.frame.height, 0, "Empty inline height should be 0")
    }

    // MARK: - Horizontal Spacing Tests

    func testInlineLayout_WithHorizontalPadding() {
        // Horizontal padding should affect width
        let text = TextElement(text: "Test")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .configureStyle { style in
                style.paddingLeft = 10
                style.paddingRight = 15
            }
            .with(children: [text])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let childLayout = layout.children[0]

        // Child should be offset by paddingLeft
        XCTAssertEqual(childLayout.frame.origin.x, 10, "Child x should be offset by paddingLeft (10)")

        // Total width should include both paddings
        let expectedWidth = 10 + childLayout.frame.width + 15
        XCTAssertEqual(layout.frame.width, expectedWidth, "Inline width should include horizontal padding")
    }

    func testInlineLayout_WithHorizontalMargins() {
        // Child horizontal margins should create spacing
        let text1 = TextElement(text: "A")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
                style.marginRight = 20
            }

        let text2 = TextElement(text: "B")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .with(children: [text1, text2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let childLayout1 = layout.children[0]
        let childLayout2 = layout.children[1]

        // Second child should be offset by first child's width + marginRight
        let expectedX = childLayout1.frame.width + 20
        XCTAssertEqual(childLayout2.frame.origin.x, expectedX, "Second child should be offset by margin")
    }

    func testInlineLayout_MultipleChildrenHorizontalFlow() {
        // Multiple children should flow horizontally
        let text1 = TextElement(text: "One")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let text2 = TextElement(text: "Two")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let text3 = TextElement(text: "Three")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .with(children: [text1, text2, text3])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let childLayout1 = layout.children[0]
        let childLayout2 = layout.children[1]
        let childLayout3 = layout.children[2]

        // Each child should be positioned after the previous one
        XCTAssertEqual(childLayout1.frame.origin.x, 0, "First child at x=0")
        XCTAssertGreaterThan(childLayout2.frame.origin.x, childLayout1.frame.maxX - 1, "Second after first")
        XCTAssertGreaterThan(childLayout3.frame.origin.x, childLayout2.frame.maxX - 1, "Third after second")
    }

    // MARK: - Vertical Padding Tests

    func testInlineLayout_VerticalPaddingDoesNotAffectLayout() {
        // Vertical padding is visual-only, doesn't affect layout positioning
        let text = TextElement(text: "Test")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .configureStyle { style in
                style.paddingTop = 20
                style.paddingBottom = 25
            }
            .with(children: [text])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let childLayout = layout.children[0]

        // Child y position should be 0 (vertical padding doesn't affect layout)
        XCTAssertEqual(childLayout.frame.origin.y, 0, "Child y should be 0 (vertical padding is visual only)")
    }

    // MARK: - Line Breaking Tests

    func testInlineLayout_SingleLine() {
        // All children fitting in one line
        let text1 = TextElement(text: "A")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let text2 = TextElement(text: "B")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .with(children: [text1, text2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let childLayout1 = layout.children[0]
        let childLayout2 = layout.children[1]

        // Both should be on the same line (y=0)
        XCTAssertEqual(childLayout1.frame.origin.y, 0, "First child on line 0")
        XCTAssertEqual(childLayout2.frame.origin.y, 0, "Second child on same line")
    }

    func testInlineLayout_MultipleLines() {
        // Create enough text to force multiple lines
        let children: [Element] = (0..<10).map { i in
            TextElement(text: "LongWord\(i)")
                .configureStyle { style in
                    style.font = UIFont.systemFont(ofSize: 16)
                    style.marginRight = 5
                }
        }

        let inline = InlineElement()
            .with(children: children)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        // Use narrow width to force wrapping
        let availableSize = CGSize(width: 150, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        // Check that some children are on different lines (different y values)
        var yPositions = Set<CGFloat>()
        for child in layout.children {
            yPositions.insert(child.frame.origin.y)
        }

        XCTAssertGreaterThan(yPositions.count, 1, "Should have multiple lines (different y positions)")
    }

    func testInlineLayout_LineBreakingPreservesOrder() {
        // Line breaking should preserve child order
        let children: [Element] = (0..<5).map { i in
            TextElement(text: "Item\(i)")
                .configureStyle { style in
                    style.font = UIFont.systemFont(ofSize: 16)
                }
        }

        let inline = InlineElement()
            .with(children: children)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 100, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        // Children should be in order (within their lines)
        for i in 0..<(layout.children.count - 1) {
            let current = layout.children[i]
            let next = layout.children[i + 1]

            // If on same line, x should increase
            if abs(current.frame.origin.y - next.frame.origin.y) < 1 {
                XCTAssertLessThan(current.frame.origin.x, next.frame.origin.x, "Children on same line should be in x order")
            }
        }
    }

    func testInlineLayout_TotalHeightWithMultipleLines() {
        // Total height should be sum of line heights
        let children: [Element] = (0..<10).map { i in
            TextElement(text: "Word\(i)")
                .configureStyle { style in
                    style.font = UIFont.systemFont(ofSize: 16)
                }
        }

        let inline = InlineElement()
            .with(children: children)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 120, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        // Height should be greater than single line height
        let singleLineHeight = layout.children[0].frame.height
        XCTAssertGreaterThan(layout.frame.height, singleLineHeight, "Multi-line height should be greater than single line")
    }

    // MARK: - Mixed Content Tests

    func testInlineLayout_MixedTextAndInlineBlock() {
        // Mix text and inline-block elements
        let text = TextElement(text: "Hello")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 50
                style.height = 30
                style.marginLeft = 5
            }

        let inline = InlineElement()
            .with(children: [text, inlineBlock])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let textLayout = layout.children[0]
        let blockLayout = layout.children[1]

        // Both should be on same line
        XCTAssertEqual(textLayout.frame.origin.y, 0, "Text on line 0")
        XCTAssertEqual(blockLayout.frame.origin.y, 0, "InlineBlock on same line")

        // InlineBlock should be after text
        XCTAssertGreaterThan(blockLayout.frame.origin.x, textLayout.frame.maxX, "InlineBlock after text")
    }

    // MARK: - Edge Cases

    func testInlineLayout_ChildWiderThanAvailable() {
        // Child wider than available width should still render
        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 200
                style.height = 50
            }

        let inline = InlineElement()
            .with(children: [inlineBlock])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        // Available width less than child
        let availableSize = CGSize(width: 100, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout
        let childLayout = layout.children[0]

        // Child should maintain its size even if it overflows
        XCTAssertEqual(childLayout.frame.width, 200, "Child should maintain width even if overflow")
    }

    func testInlineLayout_ZeroAvailableWidth() {
        // Test with zero available width
        let text = TextElement(text: "Test")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let inline = InlineElement()
            .with(children: [text])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inline))
        let availableSize = CGSize(width: 0, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineLayout

        // Should handle gracefully (each child on its own line)
        XCTAssertGreaterThanOrEqual(layout.children.count, 1, "Should have children")
    }
}
