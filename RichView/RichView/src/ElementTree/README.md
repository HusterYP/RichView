# ElementTree - 元素树模块

## 概述

ElementTree 模块定义了富文本的**语义结构**,类似于 HTML DOM 树。元素树描述了文档的逻辑组织,不涉及具体的布局计算。

## 文件列表

### 核心文件

#### [Element.swift](Element.swift)
定义元素系统的基础协议和基类:
- `Element` 协议: 所有元素的公共接口
- `ContainerElement`: 容器元素基类(可以包含子元素)
- `LeafElement`: 叶子元素基类(不能包含子元素)
- `ElementVisitor`: 访问者模式协议

#### [ElementTree.swift](ElementTree.swift)
元素树容器类,提供:
- 树遍历: `traverse()`, `forEach()`
- 元素查询: `findAll()`, `findFirst()`
- 类型查询: `allTextElements()`, `allAttachmentElements()`
- 文本提取: `textContent()`
- 统计信息: `elementCount`, `depth`

### 元素类型

| 文件 | 类 | 类型 | 说明 |
|------|-----|------|------|
| [BlockElement.swift](BlockElement.swift) | `BlockElement` | 容器 | 块级元素,对应 `display: block` |
| [InlineBlockElement.swift](InlineBlockElement.swift) | `InlineBlockElement` | 容器 | 内联块级元素,对应 `display: inline-block` |
| [InlineElement.swift](InlineElement.swift) | `InlineElement` | 容器 | 内联元素,对应 `display: inline` |
| [TextElement.swift](TextElement.swift) | `TextElement` | 叶子 | 文本内容 |
| [AttachmentElement.swift](AttachmentElement.swift) | `AttachmentElement` | 叶子 | 附件(图片、自定义View) |

## 元素类型详解

### 容器元素

#### BlockElement - 块级元素
```swift
// 用于段落、章节等块级内容
let paragraph = BlockElement()
paragraph.addChild(TextElement(text: "This is a paragraph."))
```

**特点**:
- 独占一行
- 可以包含任何类型的子元素
- 常用于段落(`<p>`)、容器(`<div>`)

#### InlineBlockElement - 内联块级元素
```swift
// 用于行内的块级容器
let badge = InlineBlockElement()
badge.style.backgroundColor = .red
badge.style.padding(4)
badge.addChild(TextElement(text: "NEW"))
```

**特点**:
- 不独占行,可与其他 inline/inline-block 元素同行
- 可以包含子元素
- 常用于按钮、标签、卡片

#### InlineElement - 内联元素
```swift
// 用于文本格式化
let bold = InlineElement()
bold.style.font = UIFont.boldSystemFont(ofSize: 16)
bold.addChild(TextElement(text: "important"))
```

**特点**:
- 不独占行,流式布局
- 用于包裹文本进行格式化
- 常用于加粗(`<b>`)、斜体(`<i>`)、链接(`<a>`)

### 叶子元素

#### TextElement - 文本元素
```swift
let text = TextElement(text: "Hello, world!")
text.style.color = .blue
```

**特点**:
- 包含实际的文本内容
- 不能有子元素
- 继承父元素的文本样式

#### AttachmentElement - 附件元素
```swift
// 图片附件
let image = UIImage(named: "photo")!
let attachment = AttachmentElement(
    content: ImageAttachment(image: image, size: CGSize(width: 100, height: 100))
)

// 自定义View附件
let customView = MyCustomView()
let viewAttachment = AttachmentElement(
    content: ViewAttachment(view: customView, size: CGSize(width: 50, height: 50))
)
```

**特点**:
- 嵌入非文本内容
- 支持图片和自定义 UIView
- 不能有子元素

## 使用示例

### 创建简单文档

```swift
import RichView

// 创建根元素
let root = BlockElement()
root.style.padding(16)

// 标题
let title = BlockElement()
title.style.font = UIFont.boldSystemFont(ofSize: 24)
title.style.marginBottom = 12
title.addChild(TextElement(text: "文档标题"))

// 段落
let paragraph = BlockElement()
paragraph.style.marginBottom = 8

paragraph.addChild(TextElement(text: "这是一个"))

// 加粗文本
let bold = InlineElement()
bold.style.font = UIFont.boldSystemFont(ofSize: 16)
bold.addChild(TextElement(text: "重要"))

paragraph.addChild(bold)
paragraph.addChild(TextElement(text: "的段落。"))

// 组装文档
root.addChild(title)
root.addChild(paragraph)

// 创建元素树
let elementTree = ElementTree(root: root)
```

### 复杂文档结构

```swift
// 创建带图片和链接的段落
let content = BlockElement()

content.addChild(TextElement(text: "访问"))

// 链接(使用 InlineElement + 自定义属性)
let link = InlineElement()
link.style.color = .systemBlue
link.style.textDecoration = .underline
link.addChild(TextElement(text: "官网"))

content.addChild(link)
content.addChild(TextElement(text: "了解更多。"))

// 插入图片
let imageAttachment = AttachmentElement(
    content: ImageAttachment(
        image: UIImage(named: "logo")!,
        size: CGSize(width: 20, height: 20)
    )
)
content.addChild(imageAttachment)

// 创建树
let tree = ElementTree(root: content)

// 查询所有文本
let allText = tree.textContent()  // "访问官网了解更多。"

// 查找特定元素
let links = tree.findAll { element in
    if let inline = element as? InlineElement {
        return inline.style.textDecoration == .underline
    }
    return false
}
```

### 树遍历

```swift
let tree = ElementTree(root: root)

// 方式1: 使用 forEach
tree.forEach { element in
    print("Element: \(type(of: element))")
}

// 方式2: 使用访问者模式
class MyVisitor: ElementVisitor {
    typealias Result = String

    func visit(_ element: BlockElement) -> String {
        return "Block"
    }

    func visit(_ element: InlineElement) -> String {
        return "Inline"
    }

    func visit(_ element: TextElement) -> String {
        return "Text: \(element.text)"
    }

    // ... 其他 visit 方法
}

let results = tree.traverse(MyVisitor())
```

## 元素操作

### 添加子元素

```swift
let parent = BlockElement()
let child = TextElement(text: "child")

// 添加单个子元素
parent.addChild(child)

// 检查父子关系
assert(child.parent === parent)
assert(parent.children.count == 1)
```

### 删除子元素

```swift
let parent = BlockElement()
let child1 = TextElement(text: "first")
let child2 = TextElement(text: "second")

parent.addChild(child1)
parent.addChild(child2)

// 删除特定子元素
parent.removeChild(child1)

// 删除所有子元素
parent.removeAllChildren()
```

### 样式继承

```swift
let parent = BlockElement()
parent.style.font = UIFont.systemFont(ofSize: 20)
parent.style.color = .red

let child = TextElement(text: "text")
parent.addChild(child)

// 子元素自动继承父元素样式
let resolved = child.resolvedStyle
// resolved.font -> 20pt (继承自父元素)
// resolved.color -> red (继承自父元素)
```

## 设计模式

### 访问者模式(Visitor Pattern)

用于在不修改元素类的情况下添加新的操作:

```swift
// 定义访问者
class CountVisitor: ElementVisitor {
    typealias Result = Int

    var textCount = 0
    var blockCount = 0

    func visit(_ element: TextElement) -> Int {
        textCount += 1
        return 1
    }

    func visit(_ element: BlockElement) -> Int {
        blockCount += 1
        return 1
    }

    // ... 其他 visit 方法
}

// 使用
let visitor = CountVisitor()
tree.traverse(visitor)
print("Texts: \(visitor.textCount), Blocks: \(visitor.blockCount)")
```

### 组合模式(Composite Pattern)

元素树使用组合模式来统一处理容器和叶子节点:

```swift
// 统一接口
protocol Element {
    var children: [Element] { get }
    func addChild(_ child: Element)
    func removeChild(_ child: Element)
}

// 容器节点
class ContainerElement: Element {
    var children: [Element] = []
    // ... 实现
}

// 叶子节点
class LeafElement: Element {
    var children: [Element] { return [] }  // 总是空
    // ... 实现
}
```

## 与 LayoutTree 的关系

```
ElementTree (语义)         LayoutTree (布局)
    │                          │
BlockElement    ──生成──>   BlockLayout
InlineElement   ──生成──>   InlineLayout
TextElement     ──生成──>   TextLayout
AttachmentElement ──生成──> AttachmentLayout
```

ElementTree 定义"是什么"(语义),LayoutTree 计算"在哪里"(布局)。

## 最佳实践

1. **合理使用元素类型**
   - 块级内容用 `BlockElement`
   - 行内格式化用 `InlineElement`
   - 纯文本用 `TextElement`

2. **样式设置**
   - 在父元素设置公共样式(利用继承)
   - 在子元素覆盖特定样式

3. **性能优化**
   - 避免过深的嵌套层级
   - 合理组织元素结构
   - 使用 `findFirst` 代替 `findAll` 当只需要一个结果时

## 参考资料

- [设计文档: ElementTree.md](../../../ElementTree.md)
- [HTML DOM 树](https://developer.mozilla.org/en-US/docs/Web/API/Document_Object_Model)
- [组合模式](https://refactoring.guru/design-patterns/composite)
- [访问者模式](https://refactoring.guru/design-patterns/visitor)
