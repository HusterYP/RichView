# RichView 代码结构

## 目录结构

```
RichView/RichView/src/
├── Common/              # 公共组件
│   └── Style.swift     # 样式定义(继承规则、盒模型等)
│
├── ElementTree/        # 元素树(语义结构)
│   ├── Element.swift              # Element协议和基类
│   ├── ElementTree.swift          # 元素树容器
│   ├── BlockElement.swift         # 块级元素
│   ├── InlineBlockElement.swift   # 内联块级元素
│   ├── InlineElement.swift        # 内联元素
│   ├── TextElement.swift          # 文本元素
│   └── AttachmentElement.swift    # 附件元素
│
└── LayoutTree/         # 布局树(布局计算)
    ├── Layout.swift               # Layout协议和基类
    ├── LayoutTree.swift           # 布局树容器
    ├── BlockLayout.swift          # 块级布局(display: block)
    ├── InlineBlockLayout.swift    # 内联块级布局(display: inline-block)
    ├── InlineLayout.swift         # 内联布局(display: inline)
    ├── TextLayout.swift           # 文本布局(CoreText)
    └── AttachmentLayout.swift     # 附件布局
```

## 模块说明

### 📦 Common - 公共模块

#### Style.swift
定义富文本样式系统:
- **继承规则**: CSS 规范的样式继承机制
  - 可继承: `font`, `color`, `textDecoration`, `fontStyle`
  - 不可继承: `margin`, `padding`, `backgroundColor`, `border`
- **盒模型**: `margin`, `padding`, `border`, `width`, `height`
- **视觉效果**: `backgroundColor`, `cornerRadius`, `borderColor`, `borderWidth`
- **文本样式**: `font`, `color`, `textDecoration`, `fontStyle`

### 🌲 ElementTree - 元素树模块

定义富文本的**语义结构**,类似于 HTML DOM 树。

#### Element.swift
- `Element` 协议: 所有元素的基础接口
- `ContainerElement`: 容器元素基类(可以有子元素)
- `LeafElement`: 叶子元素基类(不能有子元素)
- `ElementVisitor`: 访问者模式支持

#### ElementTree.swift
元素树容器,提供:
- 树遍历(`traverse`, `forEach`)
- 元素查询(`findAll`, `findFirst`)
- 类型查询(`allTextElements`, `allAttachmentElements`)
- 文本提取(`textContent()`)
- 统计信息(`elementCount`, `depth`)

#### 元素类型

| 文件 | 类 | Display 类型 | 说明 |
|------|-----|-------------|------|
| BlockElement.swift | `BlockElement` | block | 块级容器,独占一行 |
| InlineBlockElement.swift | `InlineBlockElement` | inline-block | 内联块级容器 |
| InlineElement.swift | `InlineElement` | inline | 内联容器,用于文本格式化 |
| TextElement.swift | `TextElement` | - | 文本内容叶子节点 |
| AttachmentElement.swift | `AttachmentElement` | - | 附件叶子节点(图片、View) |

### 📐 LayoutTree - 布局树模块

负责将 ElementTree 转换为可渲染的布局树,实现**布局计算**。

#### Layout.swift
- `Layout` 协议: 所有布局节点的基础接口
  - `calculateSize(availableWidth:)`: 计算尺寸
  - `performLayout(availableSize:)`: 执行布局
  - `render(in:)`: 渲染到图形上下文
- `ContainerLayout`: 容器布局基类
  - 背景渲染(`renderBackground`)
  - 边框渲染(`renderBorder`)
  - 内容区域计算(`contentRect`)
- `LeafLayout`: 叶子布局基类

#### LayoutTree.swift
布局树容器,提供:
- ElementTree → LayoutTree 转换
- 布局计算(`layout(availableSize:)`)
- 渲染输出(`render(in:)`)
- 调试信息(`description`)

#### 布局实现

| 文件 | 类 | CSS 等价 | 布局规则 |
|------|-----|---------|---------|
| BlockLayout.swift | `BlockLayout` | `display: block` | 独占一行,垂直堆叠子元素 |
| InlineBlockLayout.swift | `InlineBlockLayout` | `display: inline-block` | 不独占行,内部垂直堆叠 |
| InlineLayout.swift | `InlineLayout` | `display: inline` | 流式布局,自动换行 |
| TextLayout.swift | `TextLayout` | - | 使用 CoreText 测量和渲染文本 |
| AttachmentLayout.swift | `AttachmentLayout` | - | 嵌入自定义内容 |

## 数据流

```
用户代码
    ↓
创建 ElementTree (语义结构)
    ├─ BlockElement
    ├─ InlineElement
    ├─ TextElement
    └─ AttachmentElement
    ↓
生成 LayoutTree (布局计算)
    ├─ BlockLayout
    ├─ InlineLayout
    ├─ TextLayout
    └─ AttachmentLayout
    ↓
执行布局 layout(availableSize:)
    ├─ calculateSize() - 计算每个节点尺寸
    └─ performLayout() - 计算每个节点位置
    ↓
渲染 render(in: context)
    ├─ CoreText - 文本渲染
    └─ CoreGraphics - 背景、边框渲染
    ↓
屏幕输出
```

## 使用示例

```swift
import RichView

// 1. 创建 ElementTree (语义结构)
let rootStyle = Style()
rootStyle.font = UIFont.systemFont(ofSize: 16)
rootStyle.padding(16)

let root = BlockElement(style: rootStyle)

let paragraph = BlockElement()
paragraph.addChild(TextElement(text: "Hello "))

let boldStyle = Style()
boldStyle.font = UIFont.boldSystemFont(ofSize: 16)
let boldInline = InlineElement(style: boldStyle)
boldInline.addChild(TextElement(text: "world"))

paragraph.addChild(boldInline)
paragraph.addChild(TextElement(text: "!"))
root.addChild(paragraph)

let elementTree = ElementTree(root: root)

// 2. 生成 LayoutTree (布局计算)
let layoutTree = LayoutTree(elementTree: elementTree)

// 3. 执行布局
layoutTree.layout(availableSize: CGSize(width: 375, height: .greatestFiniteMagnitude))

// 4. 渲染
class MyRenderView: UIView {
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        // CoreText 坐标系翻转
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1.0, y: -1.0)

        layoutTree.render(in: context)
    }
}
```

## 设计原则

### 1. 分离关注点(Separation of Concerns)
- **ElementTree**: 只关心语义结构和样式定义
- **LayoutTree**: 只关心布局计算和渲染
- **Style**: 样式定义和继承规则

### 2. 单一职责(Single Responsibility)
- 每个文件只负责一个元素/布局类型
- 公共逻辑提取到基类
- 协议定义接口,基类提供默认实现

### 3. 开闭原则(Open-Closed Principle)
- 通过继承扩展新的元素类型
- 通过访问者模式支持新的遍历操作
- 布局算法可独立演化

## 技术栈

- **Swift**: 面向协议编程(POP)
- **CoreText**: 文本测量和渲染
- **CoreGraphics**: 图形渲染
- **UIKit**: 视图集成

## 构建和测试

```bash
# 安装依赖
pod install

# 构建 RichView 库
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichView build

# 构建 Demo 应用
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichViewDemo build
```

## 相关文档

- [ElementTree 设计文档](../ElementTree.md)
- [LayoutTree 设计文档](../LayoutTree.md)
- [LayoutTree 实现总结](../LAYOUTTREE_SUMMARY.md)
- [CSS 布局规范](../CSSLayout.md)
- [CoreText API 文档](../CoreText.md)
