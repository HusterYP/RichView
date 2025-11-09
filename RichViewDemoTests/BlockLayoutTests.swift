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

    // MARK: - InlineBlock in Inline Flow Tests

    func testBlockLayout_TextWithInlineBlock() {
        // Test that InlineBlockElement flows inline with text
        let block = BlockElement()
        block.addChild(TextElement(text: "Hello "))

        let inlineBlock = InlineBlockElement()
        inlineBlock.addChild(TextElement(text: "world "))
        block.addChild(inlineBlock)

        block.addChild(TextElement(text: "!"))

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let text1Layout = blockLayout.children[0]
        let inlineBlockLayout = blockLayout.children[1]
        let text2Layout = blockLayout.children[2]

        // All elements should be on the same line (y position)
        XCTAssertEqual(text1Layout.frame.origin.y, inlineBlockLayout.frame.origin.y, "Text and InlineBlock should be on same line")
        XCTAssertEqual(text1Layout.frame.origin.y, text2Layout.frame.origin.y, "All inline elements should be on same line")

        // InlineBlock should be positioned horizontally after first text
        XCTAssertGreaterThan(inlineBlockLayout.frame.origin.x, text1Layout.frame.origin.x, "InlineBlock should be after first text horizontally")

        // Second text should be positioned after InlineBlock
        XCTAssertGreaterThan(text2Layout.frame.origin.x, inlineBlockLayout.frame.origin.x, "Second text should be after InlineBlock horizontally")
    }

    func testBlockLayout_InlineBlockBetweenTexts() {
        // Test InlineBlock positioned between two texts
        let block = BlockElement()
        block.addChild(TextElement(text: "Start "))

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 50
                style.height = 20
            }
        inlineBlock.addChild(TextElement(text: "mid"))
        block.addChild(inlineBlock)

        block.addChild(TextElement(text: " End"))

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let text1Layout = blockLayout.children[0]
        let inlineBlockLayout = blockLayout.children[1]
        let text2Layout = blockLayout.children[2]

        // All on same line
        XCTAssertEqual(text1Layout.frame.origin.y, inlineBlockLayout.frame.origin.y, "Text and InlineBlock should be on same line")
        XCTAssertEqual(inlineBlockLayout.frame.origin.y, text2Layout.frame.origin.y, "All inline elements should be on same line")

        // Horizontal flow: text1 < inlineBlock < text2
        XCTAssertLessThan(text1Layout.frame.maxX, inlineBlockLayout.frame.minX + 1, "InlineBlock should start after first text")
        XCTAssertLessThan(inlineBlockLayout.frame.maxX, text2Layout.frame.minX + 1, "Second text should start after InlineBlock")

        // InlineBlock should have explicit size
        XCTAssertEqual(inlineBlockLayout.frame.width, 50, accuracy: 1, "InlineBlock should have explicit width")
        XCTAssertEqual(inlineBlockLayout.frame.height, 20, accuracy: 1, "InlineBlock should have explicit height")
    }

    func testBlockLayout_MultipleInlineBlocksInFlow() {
        // Test multiple InlineBlocks in same inline flow
        let block = BlockElement()
        block.addChild(TextElement(text: "A"))

        let inlineBlock1 = InlineBlockElement()
            .configureStyle { style in
                style.width = 30
                style.height = 15
            }
        block.addChild(inlineBlock1)

        block.addChild(TextElement(text: "B"))

        let inlineBlock2 = InlineBlockElement()
            .configureStyle { style in
                style.width = 40
                style.height = 20
            }
        block.addChild(inlineBlock2)

        block.addChild(TextElement(text: "C"))

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let textA = blockLayout.children[0]
        let ib1 = blockLayout.children[1]
        let textB = blockLayout.children[2]
        let ib2 = blockLayout.children[3]
        let textC = blockLayout.children[4]

        // All on same line (with baseline alignment, y coordinates may differ)
        // Instead, check that maxY of all elements is reasonably close (they're on the same line)
        let maxY = max(textA.frame.maxY, ib1.frame.maxY, textB.frame.maxY, ib2.frame.maxY, textC.frame.maxY)
        let minMaxY = min(textA.frame.maxY, ib1.frame.maxY, textB.frame.maxY, ib2.frame.maxY, textC.frame.maxY)
        XCTAssertLessThan(maxY - minMaxY, 25, "All elements should be on approximately the same line")

        // Horizontal flow: A < ib1 < B < ib2 < C
        var currentX = textA.frame.minX
        XCTAssertGreaterThan(ib1.frame.minX, currentX, "Elements should flow left to right")
        currentX = ib1.frame.maxX
        XCTAssertGreaterThanOrEqual(textB.frame.minX, currentX, "Elements should flow left to right")
        currentX = textB.frame.maxX
        XCTAssertGreaterThanOrEqual(ib2.frame.minX, currentX, "Elements should flow left to right")
        currentX = ib2.frame.maxX
        XCTAssertGreaterThanOrEqual(textC.frame.minX, currentX, "Elements should flow left to right")
    }

    func testBlockLayout_TextWithTrailingSpaceBeforeInlineBlock() {
        // Test that trailing spaces are preserved before InlineBlock
        let block = BlockElement()
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        block.addChild(TextElement(text: "Hello "))

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 50
                style.height = 20
            }
        block.addChild(inlineBlock)

        block.addChild(TextElement(text: "!"))

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let text1Layout = blockLayout.children[0] as! TextLayout
        let inlineBlockLayout = blockLayout.children[1]

        // Text1 should have a width that includes the trailing space
        // Without the space "Hello" should be narrower
        let text1Width = text1Layout.frame.width

        // Create a comparison text without the space
        let blockNoSpace = BlockElement()
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }
        blockNoSpace.addChild(TextElement(text: "Hello"))

        let layoutTree2 = LayoutTree(elementTree: ElementTree(root: blockNoSpace))
        layoutTree2.layout(availableSize: availableSize)

        let blockLayout2 = layoutTree2.root as! BlockLayout
        let textNoSpaceLayout = blockLayout2.children[0] as! TextLayout
        let textNoSpaceWidth = textNoSpaceLayout.frame.width

        // "Hello " should be wider than "Hello"
        XCTAssertGreaterThan(text1Width, textNoSpaceWidth, "Text with trailing space should be wider")

        // The InlineBlock should start after the trailing space
        let expectedInlineBlockX = text1Layout.frame.maxX
        XCTAssertEqual(inlineBlockLayout.frame.minX, expectedInlineBlockX, accuracy: 0.1,
                       "InlineBlock should start right after text (including trailing space)")
    }

    func testBlockLayout_InlineBlockWithTrailingSpace() {
        // Test that trailing spaces inside InlineBlockElement are preserved
        let block = BlockElement()
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        block.addChild(TextElement(text: "Hello "))

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.font = UIFont.boldSystemFont(ofSize: 16)
            }
        inlineBlock.addChild(TextElement(text: "world "))
        block.addChild(inlineBlock)

        block.addChild(TextElement(text: "!"))

        let layoutTree = LayoutTree(elementTree: ElementTree(root: block))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let blockLayout = layoutTree.root as! BlockLayout
        let text1Layout = blockLayout.children[0] as! TextLayout
        let inlineBlockLayout = blockLayout.children[1] as! InlineBlockLayout
        let text2Layout = blockLayout.children[2] as! TextLayout

        // InlineBlock should have a width that includes the trailing space in "world "
        // Create a comparison InlineBlock without the space
        let blockNoSpace = BlockElement()
        let inlineBlockNoSpace = InlineBlockElement()
            .configureStyle { style in
                style.font = UIFont.boldSystemFont(ofSize: 16)
            }
        inlineBlockNoSpace.addChild(TextElement(text: "world"))
        blockNoSpace.addChild(inlineBlockNoSpace)

        let layoutTree2 = LayoutTree(elementTree: ElementTree(root: blockNoSpace))
        layoutTree2.layout(availableSize: availableSize)

        let blockLayout2 = layoutTree2.root as! BlockLayout
        let inlineBlockNoSpaceLayout = blockLayout2.children[0] as! InlineBlockLayout

        // "world " should be wider than "world"
        XCTAssertGreaterThan(inlineBlockLayout.frame.width, inlineBlockNoSpaceLayout.frame.width,
                           "InlineBlock with 'world ' should be wider than 'world'")

        // The text2 ("!") should start after the InlineBlock (including its trailing space)
        let expectedText2X = inlineBlockLayout.frame.maxX
        XCTAssertEqual(text2Layout.frame.minX, expectedText2X, accuracy: 0.1,
                       "Text '!' should start right after InlineBlock (including trailing space)")
    }

    func testBlockLayout_NestedInlineBlocks() {
        // Test nested InlineBlockElement - InlineBlock inside InlineBlock
        let rootBlock = BlockElement()

        let outerInlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.font = UIFont.systemFont(ofSize: 16)
            }

        outerInlineBlock.addChild(TextElement(text: "Hello "))

        let innerInlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.font = UIFont.boldSystemFont(ofSize: 16)
            }
        innerInlineBlock.addChild(TextElement(text: "world "))
        outerInlineBlock.addChild(innerInlineBlock)

        outerInlineBlock.addChild(TextElement(text: "!"))

        rootBlock.addChild(outerInlineBlock)

        let layoutTree = LayoutTree(elementTree: ElementTree(root: rootBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let rootBlockLayout = layoutTree.root as! BlockLayout
        let outerInlineBlockLayout = rootBlockLayout.children[0] as! InlineBlockLayout

        // Inner InlineBlock should be laid out horizontally, not vertically
        let text1Layout = outerInlineBlockLayout.children[0] as! TextLayout
        let innerInlineBlockLayout = outerInlineBlockLayout.children[1] as! InlineBlockLayout
        let text2Layout = outerInlineBlockLayout.children[2] as! TextLayout

        // All elements should be on the same line
        XCTAssertEqual(text1Layout.frame.origin.y, innerInlineBlockLayout.frame.origin.y, accuracy: 1,
                       "Text and nested InlineBlock should be on same line")
        XCTAssertEqual(text1Layout.frame.origin.y, text2Layout.frame.origin.y, accuracy: 1,
                       "All inline elements should be on same line")

        // Elements should flow left to right
        XCTAssertGreaterThan(innerInlineBlockLayout.frame.minX, text1Layout.frame.minX,
                           "Inner InlineBlock should be after first text")
        XCTAssertGreaterThan(text2Layout.frame.minX, innerInlineBlockLayout.frame.minX,
                           "Second text should be after inner InlineBlock")
    }
}
