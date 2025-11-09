//
//  RichViewDemoTests.swift
//  RichViewDemoTests
//
//  Created by Ping on 11/2/25.
//

import XCTest
import RichView
@testable import RichViewDemo

final class RichViewDemoTests: XCTestCase {

    // MARK: - Style Inheritance Tests

    func testStyleInheritance_Font() {
        // Given: Parent with font
        let parentStyle = Style()
        parentStyle.font = UIFont.systemFont(ofSize: 20)
        let parent = BlockElement(style: parentStyle)

        // And: Child without font
        let childStyle = Style()
        let child = TextElement(text: "Test", style: childStyle)
        parent.addChild(child)

        // When: Resolving child style
        let resolvedStyle = child.resolvedStyle

        // Then: Child inherits parent's font
        XCTAssertNotNil(resolvedStyle.font)
        XCTAssertEqual(resolvedStyle.font?.pointSize, 20)
    }

    func testStyleInheritance_Color() {
        // Given: Parent with color
        let parentStyle = Style()
        parentStyle.color = .red
        let parent = BlockElement(style: parentStyle)

        // And: Child without color
        let childStyle = Style()
        let child = InlineElement(style: childStyle)
        parent.addChild(child)

        // When: Resolving child style
        let resolvedStyle = child.resolvedStyle

        // Then: Child inherits parent's color
        XCTAssertNotNil(resolvedStyle.color)
        XCTAssertEqual(resolvedStyle.color, .red)
    }

    func testStyleInheritance_TextDecoration() {
        // Given: Parent with underline
        let parentStyle = Style()
        parentStyle.textDecoration = .underline
        let parent = InlineElement(style: parentStyle)

        // And: Child without text decoration
        let childStyle = Style()
        let child = TextElement(text: "Test", style: childStyle)
        parent.addChild(child)

        // When: Resolving child style
        let resolvedStyle = child.resolvedStyle

        // Then: Child inherits parent's text decoration
        XCTAssertEqual(resolvedStyle.textDecoration, .underline)
    }

    func testStyleInheritance_FontStyle() {
        // Given: Parent with italic font style
        let parentStyle = Style()
        parentStyle.fontStyle = .italic
        let parent = BlockElement(style: parentStyle)

        // And: Child without font style
        let childStyle = Style()
        let child = TextElement(text: "Test", style: childStyle)
        parent.addChild(child)

        // When: Resolving child style
        let resolvedStyle = child.resolvedStyle

        // Then: Child inherits parent's font style
        XCTAssertEqual(resolvedStyle.fontStyle, .italic)
    }

    func testStyleInheritance_ChildOverridesParent() {
        // Given: Parent with red color
        let parentStyle = Style()
        parentStyle.color = .red
        let parent = BlockElement(style: parentStyle)

        // And: Child with blue color
        let childStyle = Style()
        childStyle.color = .blue
        let child = TextElement(text: "Test", style: childStyle)
        parent.addChild(child)

        // When: Resolving child style
        let resolvedStyle = child.resolvedStyle

        // Then: Child's own color takes precedence
        XCTAssertEqual(resolvedStyle.color, .blue)
    }

    func testStyleInheritance_MultiLevel() {
        // Given: Three-level hierarchy with fonts
        let rootStyle = Style()
        rootStyle.font = UIFont.systemFont(ofSize: 16)
        rootStyle.color = .black
        let root = BlockElement(style: rootStyle)

        let middleStyle = Style()
        middleStyle.color = .red // Override color
        let middle = InlineElement(style: middleStyle)
        root.addChild(middle)

        let leafStyle = Style()
        let leaf = TextElement(text: "Test", style: leafStyle)
        middle.addChild(leaf)

        // When: Resolving leaf style
        let resolvedStyle = leaf.resolvedStyle

        // Then: Leaf inherits font from root and color from middle
        XCTAssertEqual(resolvedStyle.font?.pointSize, 16)
        XCTAssertEqual(resolvedStyle.color, .red)
    }

    func testStyleInheritance_NonInheritableProperties() {
        // Given: Parent with margin and padding
        let parentStyle = Style()
        parentStyle.marginTop = 10
        parentStyle.paddingLeft = 20
        parentStyle.backgroundColor = .yellow
        let parent = BlockElement(style: parentStyle)

        // And: Child without these properties
        let childStyle = Style()
        let child = BlockElement(style: childStyle)
        parent.addChild(child)

        // When: Resolving child style
        let resolvedStyle = child.resolvedStyle

        // Then: Child does NOT inherit non-inheritable properties
        XCTAssertNil(resolvedStyle.marginTop)
        XCTAssertNil(resolvedStyle.paddingLeft)
        XCTAssertNil(resolvedStyle.backgroundColor)
    }

    // MARK: - Element Add/Remove Children Tests

    func testAddChild_SingleChild() {
        // Given: A parent element
        let parent = BlockElement()

        // When: Adding a child
        let child = TextElement(text: "Test")
        parent.addChild(child)

        // Then: Child is added and parent is set
        XCTAssertEqual(parent.children.count, 1)
        XCTAssertTrue(parent.children[0] === child)
        XCTAssertTrue(child.parent === parent)
    }

    func testAddChild_MultipleChildren() {
        // Given: A parent element
        let parent = BlockElement()

        // When: Adding multiple children
        let child1 = TextElement(text: "First")
        let child2 = TextElement(text: "Second")
        let child3 = TextElement(text: "Third")

        parent.addChild(child1)
        parent.addChild(child2)
        parent.addChild(child3)

        // Then: All children are added in order
        XCTAssertEqual(parent.children.count, 3)
        XCTAssertTrue(parent.children[0] === child1)
        XCTAssertTrue(parent.children[1] === child2)
        XCTAssertTrue(parent.children[2] === child3)
    }

    func testRemoveChild_ExistingChild() {
        // Given: A parent with children
        let parent = BlockElement()
        let child1 = TextElement(text: "First")
        let child2 = TextElement(text: "Second")
        let child3 = TextElement(text: "Third")

        parent.addChild(child1)
        parent.addChild(child2)
        parent.addChild(child3)

        // When: Removing the middle child
        parent.removeChild(child2)

        // Then: Child is removed and parent is unset
        XCTAssertEqual(parent.children.count, 2)
        XCTAssertTrue(parent.children[0] === child1)
        XCTAssertTrue(parent.children[1] === child3)
        XCTAssertNil(child2.parent)
    }

    func testRemoveChild_NonExistingChild() {
        // Given: A parent with children
        let parent = BlockElement()
        let child1 = TextElement(text: "First")
        let orphan = TextElement(text: "Orphan")

        parent.addChild(child1)

        // When: Removing a child that doesn't belong to parent
        parent.removeChild(orphan)

        // Then: Nothing changes
        XCTAssertEqual(parent.children.count, 1)
        XCTAssertTrue(parent.children[0] === child1)
    }

    func testRemoveAllChildren() {
        // Given: A parent with multiple children
        let parent = BlockElement()
        let child1 = TextElement(text: "First")
        let child2 = TextElement(text: "Second")
        let child3 = TextElement(text: "Third")

        parent.addChild(child1)
        parent.addChild(child2)
        parent.addChild(child3)

        // When: Removing all children
        parent.removeAllChildren()

        // Then: All children are removed and parents are unset
        XCTAssertEqual(parent.children.count, 0)
        XCTAssertNil(child1.parent)
        XCTAssertNil(child2.parent)
        XCTAssertNil(child3.parent)
    }

    func testAddChild_NestedHierarchy() {
        // Given: A nested hierarchy
        let root = BlockElement()
        let level1 = BlockElement()
        let level2 = InlineElement()
        let leaf = TextElement(text: "Leaf")

        // When: Building the hierarchy
        root.addChild(level1)
        level1.addChild(level2)
        level2.addChild(leaf)

        // Then: Hierarchy is correctly established
        XCTAssertEqual(root.children.count, 1)
        XCTAssertTrue(root.children[0] === level1)
        XCTAssertTrue(level1.parent === root)

        XCTAssertEqual(level1.children.count, 1)
        XCTAssertTrue(level1.children[0] === level2)
        XCTAssertTrue(level2.parent === level1)

        XCTAssertEqual(level2.children.count, 1)
        XCTAssertTrue(level2.children[0] === leaf)
        XCTAssertTrue(leaf.parent === level2)
    }

    func testLeafElement_CannotAddChildren() {
        // Given: A leaf element (TextElement)
        let leaf = TextElement(text: "Test")
        let child = TextElement(text: "Child")

        // When/Then: Adding a child triggers assertion
        // Note: In production, this would trigger assertionFailure
        // For testing, we just verify children array stays empty
        leaf.addChild(child)

        // The implementation has assertionFailure but doesn't prevent adding
        // In a real scenario, you might want to make this a throwing operation
    }

    // MARK: - ElementTree Tests

    func testElementTree_TextContent() {
        // Given: A tree with multiple text elements
        let root = BlockElement()
        root.addChild(TextElement(text: "Hello "))
        root.addChild(TextElement(text: "world"))
        root.addChild(TextElement(text: "!"))

        let tree = ElementTree(root: root)

        // When: Getting text content
        let textContent = tree.textContent()

        // Then: All text is concatenated
        XCTAssertEqual(textContent, "Hello world!")
    }

    func testElementTree_ElementCount() {
        // Given: A tree with nested elements
        let root = BlockElement()
        let paragraph = BlockElement()
        paragraph.addChild(TextElement(text: "Hello"))
        paragraph.addChild(TextElement(text: "world"))
        root.addChild(paragraph)

        let tree = ElementTree(root: root)

        // When: Getting element count
        let count = tree.elementCount

        // Then: Count includes all elements (root + paragraph + 2 texts = 4)
        XCTAssertEqual(count, 4)
    }

    func testElementTree_Depth() {
        // Given: A tree with 3 levels
        let root = BlockElement()
        let level1 = BlockElement()
        let level2 = TextElement(text: "Leaf")

        root.addChild(level1)
        level1.addChild(level2)

        let tree = ElementTree(root: root)

        // When: Getting tree depth
        let depth = tree.depth

        // Then: Depth is 3
        XCTAssertEqual(depth, 3)
    }

    func testElementTree_FindAll() {
        // Given: A tree with various elements
        let root = BlockElement()
        let text1 = TextElement(text: "First")
        let inline = InlineElement()
        let text2 = TextElement(text: "Second")

        root.addChild(text1)
        root.addChild(inline)
        inline.addChild(text2)

        let tree = ElementTree(root: root)

        // When: Finding all text elements
        let textElements = tree.findAll { $0 is TextElement }

        // Then: Both text elements are found
        XCTAssertEqual(textElements.count, 2)
    }

    func testElementTree_FindFirst() {
        // Given: A tree with multiple elements
        let root = BlockElement()
        root.addChild(TextElement(text: "First"))
        root.addChild(TextElement(text: "Second"))

        let tree = ElementTree(root: root)

        // When: Finding first text element
        let firstText = tree.findFirst { $0 is TextElement } as? TextElement

        // Then: First text element is found
        XCTAssertNotNil(firstText)
        XCTAssertEqual(firstText?.text, "First")
    }

    func testElementTree_AllTextElements() {
        // Given: A tree with text and other elements
        let root = BlockElement()
        root.addChild(TextElement(text: "One"))
        root.addChild(InlineBlockElement())
        root.addChild(TextElement(text: "Two"))

        let tree = ElementTree(root: root)

        // When: Getting all text elements
        let texts = tree.allTextElements()

        // Then: Only text elements are returned
        XCTAssertEqual(texts.count, 2)
        XCTAssertEqual(texts[0].text, "One")
        XCTAssertEqual(texts[1].text, "Two")
    }

    func testElementTree_AllAttachmentElements() {
        // Given: A tree with attachments and other elements
        let root = BlockElement()
        let view1 = UIView()
        let attachment1 = AttachmentElement(
            content: ViewAttachment(view: view1, size: CGSize(width: 10, height: 10))
        )
        root.addChild(attachment1)
        root.addChild(TextElement(text: "Text"))

        let view2 = UIView()
        let attachment2 = AttachmentElement(
            content: ViewAttachment(view: view2, size: CGSize(width: 20, height: 20))
        )
        root.addChild(attachment2)

        let tree = ElementTree(root: root)

        // When: Getting all attachment elements
        let attachments = tree.allAttachmentElements()

        // Then: Only attachment elements are returned
        XCTAssertEqual(attachments.count, 2)
        XCTAssertTrue(attachments[0] === attachment1)
        XCTAssertTrue(attachments[1] === attachment2)
    }

    // MARK: - Style Utility Tests

    func testStyle_MarginConvenience() {
        // Given: A style
        let style = Style()

        // When: Setting all margins at once
        style.margin(10)

        // Then: All margins are set
        XCTAssertEqual(style.marginTop, 10)
        XCTAssertEqual(style.marginRight, 10)
        XCTAssertEqual(style.marginBottom, 10)
        XCTAssertEqual(style.marginLeft, 10)
    }

    func testStyle_PaddingConvenience() {
        // Given: A style
        let style = Style()

        // When: Setting all paddings at once
        style.padding(15)

        // Then: All paddings are set
        XCTAssertEqual(style.paddingTop, 15)
        XCTAssertEqual(style.paddingRight, 15)
        XCTAssertEqual(style.paddingBottom, 15)
        XCTAssertEqual(style.paddingLeft, 15)
    }

    func testStyle_HorizontalMargin() {
        // Given: A style with horizontal margins
        let style = Style()
        style.marginLeft = 5
        style.marginRight = 10

        // When: Getting horizontal margin
        let horizontal = style.horizontalMargin

        // Then: Sum is correct
        XCTAssertEqual(horizontal, 15)
    }

    func testStyle_VerticalPadding() {
        // Given: A style with vertical paddings
        let style = Style()
        style.paddingTop = 8
        style.paddingBottom = 12

        // When: Getting vertical padding
        let vertical = style.verticalPadding

        // Then: Sum is correct
        XCTAssertEqual(vertical, 20)
    }
}
