//
//  BlockLayoutTests.swift
//  RichViewDemoTests
//
//  Unit tests for BlockLayout calculations
//

import XCTest
@testable import RichViewDemo
import RichView

class BlockLayoutTests: XCTestCase {

    // MARK: - Width Calculation Tests

    func testBlockLayout_DefaultWidth() {
        // Block should take 100% of available width by default
        let block = BlockElement()
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.width, 300, "Block should take full available width")
    }

    func testBlockLayout_ExplicitWidth() {
        // Block with explicit width should use that width
        let block = BlockElement()
            .configureStyle { style in
                style.width = 200
            }
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.width, 200, "Block should use explicit width")
    }

    func testBlockLayout_WidthWithHorizontalPadding() {
        // Block width should include padding
        let block = BlockElement()
            .configureStyle { style in
                style.paddingLeft = 10
                style.paddingRight = 20
            }
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.width, 300, "Block total width should be 300")

        // Content width should be total width minus padding
        let contentWidth = blockLayout.frame.width - 10 - 20
        XCTAssertEqual(contentWidth, 270, "Content width should be 270 (300 - 10 - 20)")
    }

    func testBlockLayout_WidthWithBorder() {
        // Block with border should account for border width
        let block = BlockElement()
            .configureStyle { style in
                style.width = 200
                style.borderWidth = 5
            }
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.width, 200, "Block should use specified width")
    }

    // MARK: - Height Calculation Tests

    func testBlockLayout_HeightWithNoChildren() {
        // Empty block should have height from padding only
        let block = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
                style.paddingBottom = 15
            }
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.height, 25, "Empty block height should be padding only (10 + 15)")
    }

    func testBlockLayout_HeightFromSingleChild() {
        // Block height should include child height plus padding
        let child = BlockElement()
            .configureStyle { style in
                style.height = 50
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
                style.paddingBottom = 15
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(parentLayout.frame.height, 75, "Parent height should be 75 (10 + 50 + 15)")
    }

    func testBlockLayout_HeightFromMultipleChildren() {
        // Block height should be sum of children heights plus padding
        let child1 = BlockElement()
            .configureStyle { style in
                style.height = 30
            }

        let child2 = BlockElement()
            .configureStyle { style in
                style.height = 40
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
                style.paddingBottom = 10
            }
            .with(children: [child1, child2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(parentLayout.frame.height, 90, "Parent height should be 90 (10 + 30 + 40 + 10)")
    }

    func testBlockLayout_ExplicitHeight() {
        // Block with explicit height should use that height
        let block = BlockElement()
            .configureStyle { style in
                style.height = 150
            }
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.height, 150, "Block should use explicit height")
    }

    // MARK: - Child Positioning Tests

    func testBlockLayout_SingleChildPosition() {
        // Child should be positioned at paddingLeft, paddingTop
        let child = BlockElement()
            .configureStyle { style in
                style.width = 100
                style.height = 50
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingLeft = 20
                style.paddingTop = 15
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout = parentLayout.children[0]

        XCTAssertEqual(childLayout.frame.origin.x, 20, "Child x should be at paddingLeft")
        XCTAssertEqual(childLayout.frame.origin.y, 15, "Child y should be at paddingTop")
    }

    func testBlockLayout_VerticalStackingOfChildren() {
        // Children should stack vertically
        let child1 = BlockElement()
            .configureStyle { style in
                style.height = 30
            }

        let child2 = BlockElement()
            .configureStyle { style in
                style.height = 40
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
                style.paddingLeft = 5
            }
            .with(children: [child1, child2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout1 = parentLayout.children[0]
        let childLayout2 = parentLayout.children[1]

        XCTAssertEqual(childLayout1.frame.origin.y, 10, "First child y should be at paddingTop")
        XCTAssertEqual(childLayout2.frame.origin.y, 40, "Second child y should be at 40 (10 + 30)")
    }

    func testBlockLayout_ChildWithMarginTop() {
        // Child margin-top should push child down
        let child = BlockElement()
            .configureStyle { style in
                style.height = 50
                style.marginTop = 20
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout = parentLayout.children[0]

        XCTAssertEqual(childLayout.frame.origin.y, 30, "Child y should be 30 (10 paddingTop + 20 marginTop)")
        XCTAssertEqual(parentLayout.frame.height, 80, "Parent height should include child margin (10 + 20 + 50)")
    }

    func testBlockLayout_ChildWithMarginBottom() {
        // Child margin-bottom should add space after child
        let child1 = BlockElement()
            .configureStyle { style in
                style.height = 30
                style.marginBottom = 15
            }

        let child2 = BlockElement()
            .configureStyle { style in
                style.height = 40
            }

        let parent = BlockElement()
            .with(children: [child1, child2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout2 = parentLayout.children[1]

        XCTAssertEqual(childLayout2.frame.origin.y, 45, "Second child y should be 45 (30 + 15 marginBottom)")
    }

    func testBlockLayout_ChildWithHorizontalMargins() {
        // Child horizontal margins should affect child positioning
        let child = BlockElement()
            .configureStyle { style in
                style.width = 100
                style.height = 50
                style.marginLeft = 25
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingLeft = 10
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout = parentLayout.children[0]

        XCTAssertEqual(childLayout.frame.origin.x, 35, "Child x should be 35 (10 paddingLeft + 25 marginLeft)")
    }

    // MARK: - Nested Block Tests

    func testBlockLayout_NestedBlocks() {
        // Test nested block hierarchy
        let grandchild = BlockElement()
            .configureStyle { style in
                style.height = 20
            }

        let child = BlockElement()
            .configureStyle { style in
                style.paddingTop = 5
                style.paddingBottom = 5
            }
            .with(children: [grandchild])

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingTop = 10
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout = parentLayout.children[0] as! BlockLayout
        let grandchildLayout = childLayout.children[0]

        XCTAssertEqual(parentLayout.frame.height, 40, "Parent height should be 40 (10 + 5 + 20 + 5)")
        XCTAssertEqual(childLayout.frame.height, 30, "Child height should be 30 (5 + 20 + 5)")
        XCTAssertEqual(grandchildLayout.frame.height, 20, "Grandchild height should be 20")
    }

    // MARK: - Edge Cases

    func testBlockLayout_ZeroAvailableWidth() {
        // Block with zero available width
        let block = BlockElement()
        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))

        let availableSize = CGSize(width: 0, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        XCTAssertEqual(blockLayout.frame.width, 0, "Block width should be 0")
    }

    func testBlockLayout_ComplexPaddingAndMargins() {
        // Test all padding and margin directions together
        let child = BlockElement()
            .configureStyle { style in
                style.width = 100
                style.height = 50
                style.marginTop = 5
                style.marginRight = 10
                style.marginBottom = 8
                style.marginLeft = 12
            }

        let parent = BlockElement()
            .configureStyle { style in
                style.paddingTop = 20
                style.paddingRight = 15
                style.paddingBottom = 25
                style.paddingLeft = 18
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: parent))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let parentLayout = layoutTree.root as! BlockLayout
        let childLayout = parentLayout.children[0]

        // Child position
        XCTAssertEqual(childLayout.frame.origin.x, 30, "Child x should be 30 (18 paddingLeft + 12 marginLeft)")
        XCTAssertEqual(childLayout.frame.origin.y, 25, "Child y should be 25 (20 paddingTop + 5 marginTop)")

        // Parent height: paddingTop + marginTop + height + marginBottom + paddingBottom
        XCTAssertEqual(parentLayout.frame.height, 108, "Parent height should be 108 (20 + 5 + 50 + 8 + 25)")
    }

    // MARK: - Inline Text Flow Tests

    func testBlockLayout_MultipleInlineTextChildren() {
        // Multiple text elements should flow inline within a block as merged text
        let text1 = TextElement(text: "Hello")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let text2 = TextElement(text: " World")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let block = BlockElement()
            .with(children: [text1, text2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let text1Layout = blockLayout.children[0] as! TextLayout
        let text2Layout = blockLayout.children[1] as! TextLayout

        // Both texts should share the same frame (merged text layout)
        XCTAssertEqual(text1Layout.frame.origin.y, text2Layout.frame.origin.y, "Text elements should share same Y position")
        XCTAssertEqual(text1Layout.frame.origin.x, text2Layout.frame.origin.x, "Text elements should share same X position (merged)")

        // They should have the same frame since they're part of merged text flow
        XCTAssertEqual(text1Layout.frame, text2Layout.frame, "Merged text elements should share the same frame")

        // Get CoreText data to verify they're using merged layout
        let (lines1, _, _) = text1Layout.getCoreTextData()
        let (lines2, _, _) = text2Layout.getCoreTextData()

        // Both should reference the same merged CTLines
        XCTAssertFalse(lines1.isEmpty, "Should have lines in merged layout")
        XCTAssertEqual(lines1.count, lines2.count, "Should share the same line count")
    }

    func testBlockLayout_InlineTextWrapping() {
        // Long inline text should wrap to multiple lines
        let text1 = TextElement(text: "This is a very long text that should wrap to the next line")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let text2 = TextElement(text: " and this continues on")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let block = BlockElement()
            .with(children: [text1, text2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 100, height: 600) // Narrow width to force wrapping
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout

        // Block height should be greater than single line height (indicating wrapping occurred)
        XCTAssertGreaterThan(blockLayout.frame.height, 20, "Block should be taller due to text wrapping")
    }

    func testBlockLayout_MixedBlockAndInlineChildren() {
        // Mix of block and inline children
        let text1 = TextElement(text: "Inline text 1")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let text2 = TextElement(text: " Inline text 2")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let innerBlock = BlockElement()
            .configureStyle { style in
                style.height = 50
            }

        let text3 = TextElement(text: "Inline text 3")
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        let block = BlockElement()
            .with(children: [text1, text2, innerBlock, text3])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let text1Layout = blockLayout.children[0]
        let text2Layout = blockLayout.children[1]
        let innerBlockLayout = blockLayout.children[2]
        let text3Layout = blockLayout.children[3]

        // text1 and text2 should be on same line (inline group)
        XCTAssertEqual(text1Layout.frame.origin.y, text2Layout.frame.origin.y, "Inline texts should be on same line")

        // innerBlock should be below the inline texts (new line, block element)
        XCTAssertGreaterThan(innerBlockLayout.frame.origin.y, text1Layout.frame.maxY - 1, "Block should be below inline texts")

        // text3 should be below innerBlock (new line after block)
        XCTAssertGreaterThan(text3Layout.frame.origin.y, innerBlockLayout.frame.maxY - 1, "Text after block should be below block")
    }
}
