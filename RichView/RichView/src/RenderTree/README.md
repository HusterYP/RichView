# RenderTree - 渲染树模块

## 概述

RenderTree 模块负责接收 LayoutTree 的布局结果并进行实际的绘制工作。它将布局计算和渲染关注点分离:

- **LayoutTree**: 负责计算位置和尺寸
- **RenderTree**: 负责实际的图形绘制

## 设计原则

### 关注点分离 (Separation of Concerns)

```
ElementTree (语义)  →  LayoutTree (布局)  →  RenderTree (渲染)
     ↓                      ↓                     ↓
  定义内容            计算位置/尺寸           执行绘制
```

**为什么要分离渲染?**

1. **职责单一**: Layout 专注于布局算法,RenderNode 专注于绘制
2. **性能优化**: 可以只更新需要重绘的节点
3. **多后端支持**: 未来可以支持不同的渲染后端 (Metal, OpenGL 等)
4. **测试友好**: 布局和渲染可以独立测试

## 文件列表

### 核心文件

#### [RenderNode.swift](RenderNode.swift)
定义渲染系统的基础协议和基类:
- `RenderNode` 协议: 所有渲染节点的公共接口
- `ContainerRenderNode`: 容器渲染节点基类
- `LeafRenderNode`: 叶子渲染节点基类

#### [RenderTree.swift](RenderTree.swift)
渲染树容器类,提供:
- LayoutTree → RenderTree 转换
- 渲染输出: `render(in:)`
- 调试信息: `description`

### 渲染节点实现

| 文件 | 类 | 说明 |
|------|-----|------|
| [BlockRenderNode.swift](BlockRenderNode.swift) | `BlockRenderNode` | 块级元素渲染 |
| [InlineBlockRenderNode.swift](InlineBlockRenderNode.swift) | `InlineBlockRenderNode` | 内联块级元素渲染 |
| [InlineRenderNode.swift](InlineRenderNode.swift) | `InlineRenderNode` | 内联元素渲染 |
| [TextRenderNode.swift](TextRenderNode.swift) | `TextRenderNode` | 文本渲染 (CoreText) |
| [AttachmentRenderNode.swift](AttachmentRenderNode.swift) | `AttachmentRenderNode` | 附件渲染 (图片/View) |

## RenderNode 协议

所有渲染节点必须实现的接口:

```swift
public protocol RenderNode: AnyObject {
    /// 渲染区域 (从布局计算获得)
    var frame: CGRect { get }

    /// 已解析的样式 (从布局计算获得)
    var resolvedStyle: Style { get }

    /// 子渲染节点
    var children: [RenderNode] { get }

    /// 渲染到图形上下文
    func render(in context: CGContext)
}
```

## 渲染节点详解

### ContainerRenderNode - 容器渲染节点

用于渲染容器元素 (Block, InlineBlock, Inline):

```swift
open class ContainerRenderNode: RenderNode {
    open func render(in context: CGContext) {
        // 1. 渲染背景
        renderBackground(in: context)

        // 2. 渲染边框
        renderBorder(in: context)

        // 3. 递归渲染子节点
        for child in children {
            child.render(in: context)
        }
    }
}
```

**背景渲染**:
- 支持纯色背景 (`backgroundColor`)
- 支持圆角 (`cornerRadius`)
- 使用 UIBezierPath 绘制圆角矩形

**边框渲染**:
- 支持边框颜色 (`borderColor`)
- 支持边框宽度 (`borderWidth`)
- 支持圆角边框

### TextRenderNode - 文本渲染节点

使用 CoreText 渲染文本:

```swift
public final class TextRenderNode: LeafRenderNode {
    private let ctLine: CTLine
    private let ascent: CGFloat
    private let descent: CGFloat

    public override func render(in context: CGContext) {
        // 计算基线位置
        let baselineY = frame.minY + ascent

        // 设置文本位置
        context.textPosition = CGPoint(x: frame.minX, y: baselineY)

        // 绘制文本
        CTLineDraw(ctLine, context)
    }
}
```

**CoreText 数据来源**:
- `ctLine`: 从 TextLayout 获取
- `ascent`, `descent`: 用于计算基线位置

### AttachmentRenderNode - 附件渲染节点

渲染图片或自定义 View:

```swift
public final class AttachmentRenderNode: LeafRenderNode {
    private let attachment: AttachmentContent

    public override func render(in context: CGContext) {
        if let imageAttachment = attachment as? ImageAttachment {
            // 翻转坐标系以正确显示图片
            context.translateBy(x: 0, y: frame.maxY)
            context.scaleBy(x: 1.0, y: -1.0)

            // 绘制图片
            context.draw(imageAttachment.image.cgImage!, in: imageRect)
        }

        // View 附件的定位由 RichView 处理
    }
}
```

## RenderTree 使用流程

### 创建 RenderTree

```swift
// 1. 已经有一个 LayoutTree (已完成布局计算)
let layoutTree = LayoutTree(elementTree: elementTree)
layoutTree.layout(availableSize: CGSize(width: 375, height: .greatestFiniteMagnitude))

// 2. 从 LayoutTree 创建 RenderTree
let renderTree = RenderTree(layoutTree: layoutTree)

// 3. 渲染到图形上下文
override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }

    // CoreText 坐标系翻转
    context.translateBy(x: 0, y: bounds.height)
    context.scaleBy(x: 1.0, y: -1.0)

    // 执行渲染
    renderTree.render(in: context)
}
```

### LayoutTree → RenderTree 转换

转换过程自动完成:

```swift
public init(layoutTree: LayoutTree) {
    self.root = RenderTree.createRenderNode(from: layoutTree.root)
}

private static func createRenderNode(from layout: Layout) -> RenderNode {
    switch layout {
    case let blockLayout as BlockLayout:
        return BlockRenderNode(frame: blockLayout.frame,
                              resolvedStyle: blockLayout.resolvedStyle)

    case let textLayout as TextLayout:
        let (ctLine, ascent, descent) = textLayout.getCoreTextData()
        return TextRenderNode(frame: textLayout.frame,
                             resolvedStyle: textLayout.resolvedStyle,
                             ctLine: ctLine, ascent: ascent, descent: descent)

    // ... 其他类型
    }
}
```

## 渲染流程

```
┌─────────────────────────────────────┐
│ RenderTree.render(in: context)      │
│  - 调用根节点的 render 方法         │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│ ContainerRenderNode.render()        │
│  1. renderBackground()              │
│     - 绘制背景色                    │
│     - 处理圆角                      │
│  2. renderBorder()                  │
│     - 绘制边框                      │
│     - 处理圆角边框                  │
│  3. 递归渲染子节点                  │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│ TextRenderNode.render()             │
│  - 计算基线位置                     │
│  - CTLineDraw() 绘制文本            │
└─────────────────────────────────────┘
```

## 与其他模块的关系

```
ElementTree                LayoutTree              RenderTree
    │                          │                       │
BlockElement     →      BlockLayout      →      BlockRenderNode
    │                          │                       │
  style              frame + resolvedStyle      frame + resolvedStyle
    │                          │                       │
children                   children                 children
                              │                       │
                      layout计算位置            render绘制图形
```

**数据流**:
1. ElementTree 定义语义和样式
2. LayoutTree 计算位置和尺寸 (frame)
3. RenderTree 使用 frame 和 style 进行绘制

## 性能优化

### 1. 增量渲染

只重绘变化的区域:

```swift
// 标记需要重绘的区域
setNeedsDisplay(dirtyRect)

// 只渲染与 dirtyRect 相交的节点
func render(in context: CGContext, dirtyRect: CGRect) {
    guard frame.intersects(dirtyRect) else { return }
    // ... 执行渲染
}
```

### 2. 离屏渲染

对复杂内容使用离屏缓存:

```swift
// 缓存渲染结果
private var cachedImage: CGImage?

func render(in context: CGContext) {
    if let image = cachedImage {
        context.draw(image, in: frame)
    } else {
        // 渲染到离屏 context
        let offscreenContext = createOffscreenContext()
        renderContent(in: offscreenContext)
        cachedImage = offscreenContext.makeImage()
    }
}
```

### 3. 跳过不可见内容

```swift
func render(in context: CGContext, visibleRect: CGRect) {
    // 跳过不在可见区域的节点
    guard frame.intersects(visibleRect) else { return }

    // 渲染可见内容
    renderContent(in: context)
}
```

## 调试工具

### 打印渲染树结构

```swift
let renderTree = RenderTree(layoutTree: layoutTree)
print(renderTree.description)
```

输出示例:
```
RenderTree (size: (375.0, 200.0))
  BlockRenderNode frame: (0.0, 0.0, 375.0, 200.0)
    BlockRenderNode frame: (16.0, 16.0, 343.0, 68.0)
      TextRenderNode frame: (16.0, 16.0, 50.0, 20.0)
      InlineRenderNode frame: (66.0, 16.0, 60.0, 20.0)
        TextRenderNode frame: (66.0, 16.0, 60.0, 20.0)
```

### 可视化调试边框

```swift
extension RenderNode {
    func debugRender(in context: CGContext) {
        // 绘制边框
        context.setStrokeColor(UIColor.red.withAlphaComponent(0.3).cgColor)
        context.stroke(frame)

        // 递归绘制子节点边框
        for child in children {
            child.debugRender(in: context)
        }
    }
}
```

## 扩展渲染系统

### 添加新的渲染效果

```swift
// 1. 扩展 ContainerRenderNode
extension ContainerRenderNode {
    func renderShadow(in context: CGContext) {
        guard let shadowColor = resolvedStyle.shadowColor,
              let shadowOffset = resolvedStyle.shadowOffset else { return }

        context.setShadow(offset: shadowOffset,
                         blur: resolvedStyle.shadowBlur ?? 0,
                         color: shadowColor.cgColor)
    }
}

// 2. 在 render 方法中调用
open func render(in context: CGContext) {
    renderShadow(in: context)
    renderBackground(in: context)
    renderBorder(in: context)
    // ...
}
```

### 支持自定义渲染节点

```swift
// 1. 创建自定义渲染节点
public final class GradientRenderNode: LeafRenderNode {
    private let colors: [UIColor]

    public override func render(in context: CGContext) {
        let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors.map { $0.cgColor } as CFArray,
            locations: nil
        )!

        context.drawLinearGradient(
            gradient,
            start: CGPoint(x: frame.minX, y: frame.minY),
            end: CGPoint(x: frame.maxX, y: frame.minY),
            options: []
        )
    }
}

// 2. 在 RenderTree 转换时注册
private static func createRenderNode(from layout: Layout) -> RenderNode {
    switch layout {
    case is GradientLayout:
        return GradientRenderNode(...)
    // ... 其他类型
    }
}
```

## 最佳实践

1. **保持渲染节点轻量**
   - 只存储必要的渲染数据
   - 避免在渲染节点中存储大量状态

2. **优化渲染性能**
   - 使用增量渲染
   - 缓存复杂内容
   - 跳过不可见区域

3. **正确处理坐标系**
   - CoreText 使用左下角原点
   - UIKit 使用左上角原点
   - 在 RichView 中统一处理翻转

4. **善用 CoreGraphics**
   - 合理使用 saveGState/restoreGState
   - 利用 UIBezierPath 简化路径绘制
   - 使用离屏渲染缓存复杂内容

## 参考资料

- [设计文档: RenderTree.md](../../../RenderTree.md)
- [CoreGraphics 文档](https://developer.apple.com/documentation/coregraphics)
- [CoreText 文档](https://developer.apple.com/documentation/coretext)
- [UIView Drawing Cycle](https://developer.apple.com/documentation/uikit/uiview/1622529-draw)
