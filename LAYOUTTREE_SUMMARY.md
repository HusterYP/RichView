# LayoutTree 实现总结

## 概述

LayoutTree 是一个基于 CSS 布局规范和 CoreText 的富文本布局系统,负责将 ElementTree 转换为可渲染的布局树。

## 实现的文件

### 1. [Layout.swift](RichView/RichView/src/Layout.swift)

**核心协议和基类**

- `Layout` 协议:定义了所有布局节点的接口
  - `calculateSize(availableWidth:)`:计算布局所需尺寸
  - `performLayout(availableSize:)`:执行布局定位
  - `render(in:)`:渲染到图形上下文

- `ContainerLayout`:容器布局基类
  - 实现背景色渲染(`renderBackground`)
  - 实现边框渲染(`renderBorder`)
  - 提供内容区域计算(`contentRect`)
  - 支持圆角(`cornerRadius`)

- `LeafLayout`:叶子节点基类(文本、附件)

### 2. [BlockLayout.swift](RichView/RichView/src/BlockLayout.swift)

**块级布局 (display: block)**

布局特性:
- ✅ 独占一行(默认宽度 100%)
- ✅ 可设置显式的 width 和 height
- ✅ 四个方向的 margin 和 padding 全部有效
- ✅ 子元素垂直堆叠

关键实现:
```swift
// 默认占满可用宽度
let width: CGFloat
if let explicitWidth = resolvedStyle.width {
    width = explicitWidth
} else {
    width = availableWidth  // 占满父元素宽度
}

// 子元素垂直布局
for child in children {
    currentY += childMarginTop
    child.frame = CGRect(x: paddingLeft + childMarginLeft, y: currentY, ...)
    currentY += childSize.height + childMarginBottom
}
```

### 3. [InlineBlockLayout.swift](RichView/RichView/src/InlineBlockLayout.swift)

**内联块级布局 (display: inline-block)**

布局特性:
- ✅ 不独占一行,可与其他 inline/inline-block 元素同行
- ✅ 可设置显式的 width 和 height
- ✅ 四个方向的 margin 和 padding 全部有效
- ✅ 内部布局类似 block(子元素垂直堆叠)

关键实现:
```swift
// 如果没有显式宽度,根据内容计算
if let explicitWidth = resolvedStyle.width {
    width = explicitWidth
} else {
    // 计算所有子元素的最大宽度
    var maxChildWidth: CGFloat = 0
    for child in children {
        maxChildWidth = max(maxChildWidth, childSize.width + margins)
    }
    width = maxChildWidth + paddingLeft + paddingRight
}
```

### 4. [InlineLayout.swift](RichView/RichView/src/InlineLayout.swift)

**内联布局 (display: inline)**

布局特性:
- ✅ 不独占一行,从左到右流式布局
- ✅ 不能设置 width/height(由内容决定)
- ✅ 只有水平方向的 margin/padding 影响布局
- ✅ 自动换行(line breaking)

关键实现:
```swift
// 将子元素分行
private func breakIntoLines(contentWidth: CGFloat) -> [[Layout]] {
    var currentLine: [Layout] = []
    var currentLineWidth: CGFloat = 0

    for child in children {
        let childTotalWidth = childMarginLeft + childSize.width + childMarginRight

        // 检查是否需要换行
        if currentLineWidth + childTotalWidth <= contentWidth || currentLine.isEmpty {
            currentLine.append(child)
            currentLineWidth += childTotalWidth
        } else {
            // 换行
            lines.append(currentLine)
            currentLine = [child]
            currentLineWidth = childTotalWidth
        }
    }
}
```

### 5. [TextLayout.swift](RichView/RichView/src/TextLayout.swift)

**文本布局(使用 CoreText)**

CoreText 集成:
- ✅ 使用 `CTLineCreateWithAttributedString` 创建文本行
- ✅ 使用 `CTLineGetTypographicBounds` 计算文本尺寸
- ✅ 使用 `CTLineDraw` 渲染文本
- ✅ 支持字体、颜色、下划线、删除线、斜体

关键实现:
```swift
func calculateSize(availableWidth: CGFloat) -> CGSize {
    // 创建属性字符串
    let attrString = createAttributedString()

    // 创建 CTLine
    let line = CTLineCreateWithAttributedString(attrString)

    // 获取排版边界
    var ascent: CGFloat = 0
    var descent: CGFloat = 0
    var leading: CGFloat = 0
    let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)

    return CGSize(width: CGFloat(width), height: ascent + descent + leading)
}

func render(in context: CGContext) {
    var ascent: CGFloat = 0
    var descent: CGFloat = 0
    CTLineGetTypographicBounds(line, &ascent, &descent, nil)

    // 基线位置
    let baselineY = frame.minY + ascent
    context.textPosition = CGPoint(x: frame.minX, y: baselineY)

    // 绘制文本
    CTLineDraw(line, context)
}
```

支持的样式:
- `font`:字体
- `color`:文字颜色
- `textDecoration`:下划线(`.underline`)、删除线(`.lineThrough`)
- `fontStyle`:斜体(`.italic`)

### 6. [AttachmentLayout.swift](RichView/RichView/src/AttachmentLayout.swift)

**附件布局(图片、自定义 View)**

特性:
- ✅ 返回附件的固有尺寸
- ✅ 将 UIView 定位到布局位置

### 7. [LayoutTree.swift](RichView/RichView/src/LayoutTree.swift)

**布局树容器**

核心功能:
1. **从 ElementTree 生成 LayoutTree**
   ```swift
   init(elementTree: ElementTree) {
       self.elementTree = elementTree
       self.root = LayoutTree.createLayout(from: elementTree.root)
       buildLayoutHierarchy(layout: self.root, element: elementTree.root)
   }
   ```

2. **执行布局计算**
   ```swift
   func layout(availableSize: CGSize) {
       // 计算尺寸
       let size = root.calculateSize(availableWidth: availableSize.width)

       // 设置根节点位置
       root.frame = CGRect(origin: .zero, size: size)

       // 递归布局子节点
       root.performLayout(availableSize: size)
   }
   ```

3. **渲染布局树**
   ```swift
   func render(in context: CGContext) {
       root.render(in: context)
   }
   ```

4. **调试信息**
   - 实现 `CustomStringConvertible`
   - 打印布局树结构和每个节点的 frame

## 使用示例

### 完整流程

```swift
// 1. 创建 ElementTree
let elementTree = createSampleTree()

// 2. 从 ElementTree 创建 LayoutTree
let layoutTree = LayoutTree(elementTree: elementTree)

// 3. 执行布局计算
let availableSize = CGSize(width: 375, height: .greatestFiniteMagnitude)
layoutTree.layout(availableSize: availableSize)

// 4. 在自定义 View 中渲染
class LayoutRenderView: UIView {
    let layoutTree: LayoutTree

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        // CoreText 坐标系翻转(原点在左下角)
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1.0, y: -1.0)

        // 渲染布局树
        layoutTree.render(in: context)
    }
}
```

## 布局规则总结

| 类型 | 独占一行 | 显式尺寸 | margin 生效方向 | padding 生效方向 | 子元素布局 |
|------|---------|---------|---------------|----------------|-----------|
| **Block** | ✅ | width, height | 上下左右 | 上下左右 | 垂直堆叠 |
| **InlineBlock** | ❌ | width, height | 上下左右 | 上下左右 | 垂直堆叠 |
| **Inline** | ❌ | ❌(由内容决定) | 左右 | 左右(垂直仅视觉) | 水平流式+换行 |
| **Text** | - | ❌(CoreText 测量) | - | - | - |
| **Attachment** | - | ❌(固有尺寸) | - | - | - |

## CoreText 核心 API 使用

### 文本测量
```swift
// 创建文本行
let line = CTLineCreateWithAttributedString(attributedString)

// 获取排版边界(宽度、上行、下行、行间距)
var ascent: CGFloat = 0
var descent: CGFloat = 0
var leading: CGFloat = 0
let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
let height = ascent + descent + leading
```

### 文本渲染
```swift
// 设置基线位置
context.textPosition = CGPoint(x: x, y: baselineY)

// 绘制文本行
CTLineDraw(line, context)
```

### 坐标系转换
```swift
// CoreText 使用左下角为原点的坐标系
// 需要翻转以匹配 UIKit(左上角为原点)
context.translateBy(x: 0, y: bounds.height)
context.scaleBy(x: 1.0, y: -1.0)
```

## 与 ElementTree 的关系

```
ElementTree (语义结构)
    ↓
LayoutTree (布局计算)
    ↓
CGContext (渲染输出)
```

- **ElementTree**:定义富文本的语义结构和样式
- **LayoutTree**:根据 CSS 布局规则计算每个元素的位置和尺寸
- **Rendering**:使用 CoreText 和 CoreGraphics 渲染到屏幕

## 已实现的功能

✅ 完整的 CSS 布局模型(block, inline-block, inline)
✅ 基于 CoreText 的文本测量和渲染
✅ 样式继承(font, color, textDecoration, fontStyle)
✅ 盒模型(margin, padding, border, background)
✅ 圆角支持(cornerRadius)
✅ 自动换行(line breaking for inline elements)
✅ 附件支持(图片、自定义 View)
✅ 调试信息(打印布局树结构)

## Demo 位置

- 主要实现:[RichView/RichView/src/*.swift](RichView/RichView/src/)
- 使用示例:[RichViewDemo/ViewController.swift](RichViewDemo/ViewController.swift)
  - `demoLayoutTree()`:演示 LayoutTree 的创建和渲染
  - `LayoutRenderView`:自定义渲染视图

## 构建和运行

```bash
# 安装依赖
pod install

# 构建 RichView 库
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichView build

# 构建 Demo 应用
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichViewDemo build

# 运行 Demo
# 在 Xcode 中打开 RichViewDemo.xcworkspace 并运行
```

## 参考文档

- CSS 布局规范:[CSSLayout.md](CSSLayout.md)
- CoreText API 文档:[CoreText.md](CoreText.md)
- ElementTree 设计:[ElementTree.md](ElementTree.md)
