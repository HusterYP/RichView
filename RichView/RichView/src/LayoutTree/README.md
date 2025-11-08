# LayoutTree - 布局树模块

## 概述

LayoutTree 模块负责将 ElementTree 转换为可渲染的布局树,实现 **CSS 布局规则**和**布局计算**。

基于 CoreText 进行文本测量和渲染,支持 block、inline-block、inline 三种布局模式。

## 文件列表

### 核心文件

#### [Layout.swift](Layout.swift)
定义布局系统的基础协议和基类:
- `Layout` 协议: 所有布局节点的公共接口
- `ContainerLayout`: 容器布局基类
- `LeafLayout`: 叶子布局基类

#### [LayoutTree.swift](LayoutTree.swift)
布局树容器类,提供:
- ElementTree → LayoutTree 转换
- 布局计算: `layout(availableSize:)`
- 渲染输出: `render(in:)`
- 调试信息: `description`

### 布局实现

| 文件 | 类 | CSS 等价 | 说明 |
|------|-----|---------|------|
| [BlockLayout.swift](BlockLayout.swift) | `BlockLayout` | `display: block` | 块级布局 |
| [InlineBlockLayout.swift](InlineBlockLayout.swift) | `InlineBlockLayout` | `display: inline-block` | 内联块级布局 |
| [InlineLayout.swift](InlineLayout.swift) | `InlineLayout` | `display: inline` | 内联流式布局 |
| [TextLayout.swift](TextLayout.swift) | `TextLayout` | - | 文本布局(CoreText) |
| [AttachmentLayout.swift](AttachmentLayout.swift) | `AttachmentLayout` | - | 附件布局 |

## Layout 协议

所有布局节点必须实现的接口:

```swift
public protocol Layout: AnyObject {
    /// 源元素
    var element: Element { get }

    /// 已解析的样式(包含继承)
    var resolvedStyle: Style { get }

    /// 计算后的frame
    var frame: CGRect { get set }

    /// 父布局节点
    var parent: Layout? { get set }

    /// 子布局节点
    var children: [Layout] { get set }

    /// 计算所需尺寸
    func calculateSize(availableWidth: CGFloat) -> CGSize

    /// 执行布局(计算位置)
    func performLayout(availableSize: CGSize)

    /// 渲染到图形上下文
    func render(in context: CGContext)
}
```

## 布局类型详解

### BlockLayout - 块级布局

对应 CSS `display: block`,实现块级元素的布局规则。

**布局特性**:
- ✅ 独占一行(默认宽度 100%)
- ✅ 可设置显式 width 和 height
- ✅ 四个方向的 margin/padding 全部有效
- ✅ 子元素垂直堆叠

**尺寸计算**:
```swift
// 宽度
if let explicitWidth = resolvedStyle.width {
    width = explicitWidth  // 使用显式宽度
} else {
    width = availableWidth  // 默认占满可用宽度
}

// 高度
if let explicitHeight = resolvedStyle.height {
    height = explicitHeight  // 使用显式高度
} else {
    // 根据子元素内容计算
    height = paddingTop + childrenHeight + paddingBottom
}
```

**布局算法**:
```swift
var currentY = paddingTop

for child in children {
    currentY += child.marginTop

    child.frame = CGRect(
        x: paddingLeft + child.marginLeft,
        y: currentY,
        width: childWidth,
        height: childHeight
    )

    currentY += childHeight + child.marginBottom
}
```

### InlineBlockLayout - 内联块级布局

对应 CSS `display: inline-block`,结合了 inline 和 block 的特性。

**布局特性**:
- ✅ 不独占行,可与其他 inline/inline-block 元素同行
- ✅ 可设置显式 width 和 height
- ✅ 四个方向的 margin/padding 全部有效
- ✅ 内部子元素垂直堆叠(类似 block)

**对外表现**: 像 inline 元素一样流式布局
**对内表现**: 像 block 元素一样垂直堆叠子元素

**使用场景**:
- 按钮、标签、徽章
- 需要精确控制尺寸的行内元素
- 卡片式布局

### InlineLayout - 内联流式布局

对应 CSS `display: inline`,实现文本流式布局。

**布局特性**:
- ✅ 不独占行,从左到右流式布局
- ✅ 尺寸由内容决定(不能设置 width/height)
- ✅ 只有水平 margin/padding 影响布局
- ✅ 自动换行(line breaking)

**换行算法**:
```swift
private func breakIntoLines(contentWidth: CGFloat) -> [[Layout]] {
    var lines: [[Layout]] = []
    var currentLine: [Layout] = []
    var currentLineWidth: CGFloat = 0

    for child in children {
        let childTotalWidth = marginLeft + childWidth + marginRight

        if currentLineWidth + childTotalWidth <= contentWidth {
            // 当前行放得下
            currentLine.append(child)
            currentLineWidth += childTotalWidth
        } else {
            // 需要换行
            lines.append(currentLine)
            currentLine = [child]
            currentLineWidth = childTotalWidth
        }
    }

    return lines
}
```

**使用场景**:
- 文本格式化(加粗、斜体、颜色)
- 标签云、面包屑导航
- 任何需要自动换行的内容

### TextLayout - 文本布局

使用 CoreText 进行文本测量和渲染。

**CoreText 集成**:
```swift
// 1. 创建属性字符串
let attributes: [NSAttributedString.Key: Any] = [
    .font: resolvedStyle.font,
    .foregroundColor: resolvedStyle.color,
    .underlineStyle: NSUnderlineStyle.single.rawValue
]
let attrString = NSAttributedString(string: text, attributes: attributes)

// 2. 创建 CTLine
let line = CTLineCreateWithAttributedString(attrString)

// 3. 测量尺寸
var ascent: CGFloat = 0
var descent: CGFloat = 0
var leading: CGFloat = 0
let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
let height = ascent + descent + leading

// 4. 渲染
context.textPosition = CGPoint(x: x, y: baselineY)
CTLineDraw(line, context)
```

**支持的样式**:
- ✅ 字体(`font`)
- ✅ 颜色(`color`)
- ✅ 下划线(`textDecoration: .underline`)
- ✅ 删除线(`textDecoration: .lineThrough`)
- ✅ 斜体(`fontStyle: .italic`)

### AttachmentLayout - 附件布局

嵌入图片或自定义 UIView。

```swift
// 尺寸由附件内容决定
func calculateSize(availableWidth: CGFloat) -> CGSize {
    return attachmentElement.content.size
}

// 渲染时定位view
func render(in context: CGContext) {
    let view = attachmentElement.content.view
    view.frame = frame
}
```

## 使用流程

### 完整示例

```swift
import RichView

// 1. 创建 ElementTree
let root = BlockElement()
root.style.padding(16)

let paragraph = BlockElement()
paragraph.addChild(TextElement(text: "Hello "))

let bold = InlineElement()
bold.style.font = UIFont.boldSystemFont(ofSize: 16)
bold.addChild(TextElement(text: "world"))

paragraph.addChild(bold)
paragraph.addChild(TextElement(text: "!"))
root.addChild(paragraph)

let elementTree = ElementTree(root: root)

// 2. 生成 LayoutTree
let layoutTree = LayoutTree(elementTree: elementTree)

// 3. 执行布局
let availableSize = CGSize(width: 375, height: .greatestFiniteMagnitude)
layoutTree.layout(availableSize: availableSize)

// 4. 渲染
class MyView: UIView {
    let layoutTree: LayoutTree

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        // CoreText 坐标系翻转(左下角原点 → 左上角原点)
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1.0, y: -1.0)

        // 渲染布局树
        layoutTree.render(in: context)
    }
}
```

### 布局流程

```
┌─────────────────────────────────────┐
│ LayoutTree.init(elementTree)        │
│  - 遍历 ElementTree                 │
│  - 为每个 Element 创建对应的 Layout │
│  - 建立父子关系                     │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│ layoutTree.layout(availableSize)    │
│  - calculateSize(availableWidth)    │
│    · 递归计算每个节点所需尺寸       │
│    · 考虑 padding/margin/border     │
│  - performLayout(availableSize)     │
│    · 递归计算每个节点的位置         │
│    · 设置 frame                     │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│ layoutTree.render(in: context)      │
│  - renderBackground (背景色/圆角)   │
│  - renderBorder (边框)              │
│  - CTLineDraw (文本)                │
│  - 递归渲染子节点                   │
└─────────────────────────────────────┘
```

## 布局规则对照表

| 布局类型 | 独占一行 | 显式尺寸 | margin 生效 | padding 生效 | 子元素布局 |
|---------|---------|---------|------------|-------------|-----------|
| **Block** | ✅ | width, height | 上下左右 | 上下左右 | 垂直堆叠 |
| **InlineBlock** | ❌ | width, height | 上下左右 | 上下左右 | 垂直堆叠 |
| **Inline** | ❌ | ❌(由内容决定) | 左右 | 左右 | 水平流式+换行 |
| **Text** | - | ❌(CoreText测量) | - | - | - |
| **Attachment** | - | ❌(固有尺寸) | - | - | - |

## 渲染功能

### 背景渲染

```swift
func renderBackground(in context: CGContext) {
    guard let backgroundColor = resolvedStyle.backgroundColor else { return }

    context.setFillColor(backgroundColor.cgColor)

    if let cornerRadius = resolvedStyle.cornerRadius, cornerRadius > 0 {
        // 圆角矩形
        let path = UIBezierPath(roundedRect: frame, cornerRadius: cornerRadius)
        context.addPath(path.cgPath)
        context.fillPath()
    } else {
        // 普通矩形
        context.fill(frame)
    }
}
```

### 边框渲染

```swift
func renderBorder(in context: CGContext) {
    guard let borderColor = resolvedStyle.borderColor,
          let borderWidth = resolvedStyle.borderWidth else { return }

    context.setStrokeColor(borderColor.cgColor)
    context.setLineWidth(borderWidth)

    let borderRect = frame.insetBy(dx: borderWidth/2, dy: borderWidth/2)

    if let cornerRadius = resolvedStyle.cornerRadius, cornerRadius > 0 {
        let path = UIBezierPath(roundedRect: borderRect, cornerRadius: cornerRadius)
        context.addPath(path.cgPath)
        context.strokePath()
    } else {
        context.stroke(borderRect)
    }
}
```

## CoreText 坐标系

CoreText 使用**左下角为原点**的坐标系,而 UIKit 使用**左上角为原点**。

**坐标系转换**:
```swift
override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }

    // 翻转Y轴
    context.translateBy(x: 0, y: bounds.height)
    context.scaleBy(x: 1.0, y: -1.0)

    // 现在可以使用 CoreText 坐标系
    layoutTree.render(in: context)
}
```

**基线对齐**:
```swift
// CoreText 使用基线(baseline)作为Y轴参考点
// baseline = frame.minY + ascent

var ascent: CGFloat = 0
var descent: CGFloat = 0
CTLineGetTypographicBounds(line, &ascent, &descent, nil)

let baselineY = frame.minY + ascent
context.textPosition = CGPoint(x: frame.minX, y: baselineY)
```

## 性能优化

1. **缓存 CTLine**
   - TextLayout 缓存创建的 CTLine
   - 避免重复创建和测量

2. **延迟布局**
   - 只在需要时执行布局计算
   - 样式改变时标记需要重新布局

3. **增量更新**
   - 局部更新而非全量重新布局
   - 跟踪脏区域(dirty rect)

## 调试工具

### 打印布局树

```swift
let layoutTree = LayoutTree(elementTree: elementTree)
layoutTree.layout(availableSize: CGSize(width: 375, height: .greatestFiniteMagnitude))

print(layoutTree.description)
```

输出示例:
```
LayoutTree (size: (375.0, 0.0))
BlockLayout frame: (0.0, 0.0, 375.0, 100.0)
  BlockLayout frame: (16.0, 16.0, 343.0, 68.0)
    TextLayout("Hello ") frame: (16.0, 16.0, 50.0, 20.0)
    InlineLayout frame: (66.0, 16.0, 60.0, 20.0)
      TextLayout("world") frame: (66.0, 16.0, 60.0, 20.0)
    TextLayout("!") frame: (126.0, 16.0, 10.0, 20.0)
```

### 可视化调试

在渲染时绘制布局边框:
```swift
// 调试模式:绘制所有 frame
extension Layout {
    func debugDraw(in context: CGContext) {
        context.setStrokeColor(UIColor.red.withAlphaComponent(0.3).cgColor)
        context.setLineWidth(1)
        context.stroke(frame)

        for child in children {
            child.debugDraw(in: context)
        }
    }
}
```

## 与 ElementTree 的关系

```
ElementTree                    LayoutTree
    │                              │
BlockElement       ──转换──>    BlockLayout
    │                              │
  style                        resolvedStyle
    │                              │
children (Element)            children (Layout)
```

**转换规则**:
- `BlockElement` → `BlockLayout`
- `InlineBlockElement` → `InlineBlockLayout`
- `InlineElement` → `InlineLayout`
- `TextElement` → `TextLayout`
- `AttachmentElement` → `AttachmentLayout`

## 扩展布局系统

添加新的布局类型:

```swift
// 1. 创建新的布局类
public final class GridLayout: ContainerLayout {
    public override func calculateSize(availableWidth: CGFloat) -> CGSize {
        // 实现网格布局的尺寸计算
    }

    public override func performLayout(availableSize: CGSize) {
        // 实现网格布局算法
    }
}

// 2. 在 LayoutTree 中注册
extension LayoutTree {
    private static func createLayout(from element: Element) -> Layout {
        switch element {
        case is GridElement:
            return GridLayout(element: element)
        // ... 其他类型
        }
    }
}
```

## 参考资料

- [设计文档: LayoutTree.md](../../../LayoutTree.md)
- [实现总结: LAYOUTTREE_SUMMARY.md](../../../LAYOUTTREE_SUMMARY.md)
- [CSS 布局规范](../../../CSSLayout.md)
- [CoreText API 文档](../../../CoreText.md)
- [CSS Display](https://developer.mozilla.org/en-US/docs/Web/CSS/display)
- [CSS Box Model](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_Box_Model)
