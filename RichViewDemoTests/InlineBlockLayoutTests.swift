//
//  InlineBlockLayoutTests.swift
//  RichViewDemoTests
//
//  Unit tests for InlineBlockLayout calculations
//

import XCTest
@testable import RichViewDemo
import RichView

class InlineBlockLayoutTests: XCTestCase {

    // MARK: - Width Calculation Tests

    func testInlineBlockLayout_ExplicitWidth() {
        // InlineBlock with explicit width should use that width
        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 150
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.width, 150, "InlineBlock should use explicit width")
    }

    func testInlineBlockLayout_WidthFromContent() {
        // InlineBlock without explicit width should calculate from content
        let child = BlockElement()
            .configureStyle { style in
                style.width = 100
                style.height = 50
            }

        let inlineBlock = InlineBlockElement()
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.width, 100, "InlineBlock width should match child width")
    }

    func testInlineBlockLayout_WidthWithPadding() {
        // InlineBlock width should include padding
        let child = BlockElement()
            .configureStyle { style in
                style.width = 100
                style.height = 50
            }

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.paddingLeft = 15
                style.paddingRight = 20
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.width, 135, "InlineBlock width should be 135 (15 + 100 + 20)")
    }

    func testInlineBlockLayout_WidthWithMultipleChildren() {
        // InlineBlock width should be max of children widths (they stack vertically)
        let child1 = BlockElement()
            .configureStyle { style in
                style.width = 80
                style.height = 30
            }

        let child2 = BlockElement()
            .configureStyle { style in
                style.width = 120
                style.height = 40
            }

        let inlineBlock = InlineBlockElement()
            .with(children: [child1, child2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.width, 120, "InlineBlock width should be max child width (120)")
    }

    // MARK: - Height Calculation Tests

    func testInlineBlockLayout_ExplicitHeight() {
        // InlineBlock with explicit height should use that height
        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.height = 100
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.height, 100, "InlineBlock should use explicit height")
    }

    func testInlineBlockLayout_HeightFromContent() {
        // InlineBlock height should be sum of children heights (vertical stacking)
        let child1 = BlockElement()
            .configureStyle { style in
                style.height = 30
            }

        let child2 = BlockElement()
            .configureStyle { style in
                style.height = 50
            }

        let inlineBlock = InlineBlockElement()
            .with(children: [child1, child2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.height, 80, "InlineBlock height should be 80 (30 + 50)")
    }

    func testInlineBlockLayout_HeightWithPadding() {
        // InlineBlock height should include padding
        let child = BlockElement()
            .configureStyle { style in
                style.height = 50
            }

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.paddingTop = 10
                style.paddingBottom = 15
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.height, 75, "InlineBlock height should be 75 (10 + 50 + 15)")
    }

    func testInlineBlockLayout_EmptyInlineBlock() {
        // Empty InlineBlock should have size from padding only
        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.paddingLeft = 10
                style.paddingRight = 15
                style.paddingTop = 8
                style.paddingBottom = 12
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        XCTAssertEqual(layout.frame.width, 25, "Empty InlineBlock width should be 25 (10 + 15)")
        XCTAssertEqual(layout.frame.height, 20, "Empty InlineBlock height should be 20 (8 + 12)")
    }

    // MARK: - Internal Layout Tests

    func testInlineBlockLayout_ChildrenStackVertically() {
        // Children inside InlineBlock should stack vertically
        let child1 = BlockElement()
            .configureStyle { style in
                style.height = 30
            }

        let child2 = BlockElement()
            .configureStyle { style in
                style.height = 40
            }

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.paddingTop = 10
            }
            .with(children: [child1, child2])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        let childLayout1 = layout.children[0]
        let childLayout2 = layout.children[1]

        XCTAssertEqual(childLayout1.frame.origin.y, 10, "First child y should be at paddingTop (10)")
        XCTAssertEqual(childLayout2.frame.origin.y, 40, "Second child y should be at 40 (10 + 30)")
    }

    func testInlineBlockLayout_ChildWithMargins() {
        // Child margins should affect positioning inside InlineBlock
        let child = BlockElement()
            .configureStyle { style in
                style.height = 50
                style.marginTop = 10
                style.marginLeft = 15
            }

        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.paddingTop = 5
                style.paddingLeft = 8
            }
            .with(children: [child])

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout
        let childLayout = layout.children[0]

        XCTAssertEqual(childLayout.frame.origin.x, 23, "Child x should be 23 (8 paddingLeft + 15 marginLeft)")
        XCTAssertEqual(childLayout.frame.origin.y, 15, "Child y should be 15 (5 paddingTop + 10 marginTop)")
    }

    // MARK: - Margin Tests

    func testInlineBlockLayout_WithMargins() {
        // InlineBlock margins affect positioning but not its own frame size
        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 100
                style.height = 50
                style.marginTop = 10
                style.marginLeft = 15
                style.marginRight = 20
                style.marginBottom = 12
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout

        // Margins don't affect the element's own frame size
        XCTAssertEqual(layout.frame.width, 100, "InlineBlock width should be 100 (margins don't affect)")
        XCTAssertEqual(layout.frame.height, 50, "InlineBlock height should be 50 (margins don't affect)")
    }

    // MARK: - Border and Background Tests

    func testInlineBlockLayout_WithBorderAndBackground() {
        // InlineBlock with border and background should still calculate size correctly
        let inlineBlock = InlineBlockElement()
            .configureStyle { style in
                style.width = 120
                style.height = 80
                style.borderWidth = 3
                style.borderColor = .blue
                style.backgroundColor = .yellow
                style.cornerRadius = 8
            }

        let layoutTree = LayoutTree(elementTree: ElementTree(root: inlineBlock))
        let availableSize = CGSize(width: 300, height: 600)
        layoutTree.layout(availableSize: availableSize)

        let layout = layoutTree.root as! InlineBlockLayout

        XCTAssertEqual(layout.frame.width, 120, "InlineBlock width should be 120")
        XCTAssertEqual(layout.frame.height, 80, "InlineBlock height should be 80")
        XCTAssertEqual(layout.resolvedStyle.borderWidth, 3, "Border width should be 3")
    }
}
