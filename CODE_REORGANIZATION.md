# RichView 代码重组完成

## 📂 新的代码结构

代码已按照 ElementTree 和 LayoutTree 分类重新组织:

```
RichView/RichView/src/
├── README.md                    # 总体架构文档
│
├── Common/                      # 🔧 公共模块
│   ├── README.md               # Common 模块文档
│   └── Style.swift            # 样式系统(继承、盒模型)
│
├── ElementTree/                 # 🌲 元素树模块(语义结构)
│   ├── README.md               # ElementTree 模块文档
│   ├── Element.swift           # Element协议和基类
│   ├── ElementTree.swift       # 元素树容器
│   ├── BlockElement.swift      # 块级元素
│   ├── InlineBlockElement.swift # 内联块级元素
│   ├── InlineElement.swift     # 内联元素
│   ├── TextElement.swift       # 文本元素
│   └── AttachmentElement.swift # 附件元素
│
└── LayoutTree/                  # 📐 布局树模块(布局计算)
    ├── README.md               # LayoutTree 模块文档
    ├── Layout.swift            # Layout协议和基类
    ├── LayoutTree.swift        # 布局树容器
    ├── BlockLayout.swift       # 块级布局(display: block)
    ├── InlineBlockLayout.swift # 内联块级布局(display: inline-block)
    ├── InlineLayout.swift      # 内联布局(display: inline)
    ├── TextLayout.swift        # 文本布局(CoreText)
    └── AttachmentLayout.swift  # 附件布局
```

## 📋 文件统计

| 模块 | 文件数 | 说明 |
|------|-------|------|
| **Common** | 1 | 公共组件(Style) |
| **ElementTree** | 7 | 元素树实现 |
| **LayoutTree** | 7 | 布局树实现 |
| **文档** | 4 | README 文档 |
| **总计** | 19 | - |

## 🎯 模块职责

### Common - 公共模块
**职责**: 提供公共组件和工具类
**核心类**: `Style`
**功能**:
- ✅ CSS 样式继承规则
- ✅ 盒模型(margin, padding, border)
- ✅ 文本样式(font, color, decoration)
- ✅ 视觉效果(background, corner)

### ElementTree - 元素树模块
**职责**: 定义富文本的语义结构
**核心类**: `Element`, `ElementTree`
**功能**:
- ✅ 5种元素类型(Block, InlineBlock, Inline, Text, Attachment)
- ✅ 父子关系管理
- ✅ 样式继承
- ✅ 树遍历和查询
- ✅ 访问者模式支持

### LayoutTree - 布局树模块
**职责**: 布局计算和渲染
**核心类**: `Layout`, `LayoutTree`
**功能**:
- ✅ ElementTree → LayoutTree 转换
- ✅ CSS 布局规则(block, inline-block, inline)
- ✅ CoreText 文本测量和渲染
- ✅ 背景、边框渲染
- ✅ 圆角支持

## 📖 文档结构

每个模块都包含详细的 README 文档:

### [src/README.md](src/README.md)
总体架构文档,包含:
- 目录结构说明
- 模块职责划分
- 数据流说明
- 使用示例
- 设计原则

### [src/Common/README.md](src/Common/README.md)
Common 模块文档,包含:
- Style 类详细说明
- 继承规则详解
- 盒模型使用
- 样式解析流程

### [src/ElementTree/README.md](src/ElementTree/README.md)
ElementTree 模块文档,包含:
- 元素类型详解
- 使用示例
- 树遍历方法
- 设计模式说明

### [src/LayoutTree/README.md](src/LayoutTree/README.md)
LayoutTree 模块文档,包含:
- 布局类型详解
- 布局算法说明
- CoreText 集成
- 渲染流程
- 调试工具

## 🔄 数据流

```
用户代码
    ↓
创建 ElementTree (语义结构)
    ├─ Style (样式定义)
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
    ├─ calculateSize() - 计算尺寸
    └─ performLayout() - 计算位置
    ↓
渲染 render(in: context)
    ├─ CoreText - 文本渲染
    └─ CoreGraphics - 背景/边框渲染
    ↓
屏幕输出
```

## ✅ 构建验证

重组后的代码已通过构建测试:

```bash
$ xcodebuild -workspace RichViewDemo.xcworkspace \\
             -scheme RichViewDemo \\
             -sdk iphonesimulator \\
             build

** BUILD SUCCEEDED **
```

所有文件正确编译,没有错误。

## 🎨 设计优势

### 1. 清晰的模块划分
- **Common**: 公共组件
- **ElementTree**: 语义结构
- **LayoutTree**: 布局计算

每个模块职责单一,易于理解和维护。

### 2. 文件组织合理
- 同类型文件放在同一目录
- 每个模块有独立的 README
- 降低认知负担

### 3. 易于扩展
- 添加新元素类型: 在 ElementTree 目录添加
- 添加新布局类型: 在 LayoutTree 目录添加
- 修改样式系统: 在 Common 目录修改

### 4. 符合设计原则
- **单一职责原则**: 每个模块只做一件事
- **开闭原则**: 对扩展开放,对修改封闭
- **分离关注点**: 语义、样式、布局各自独立

## 📚 使用指南

### 快速开始

1. **引入框架**
```swift
import RichView
```

2. **创建元素树** (ElementTree 模块)
```swift
let root = BlockElement()
root.style.padding(16)  // Common 模块

let text = TextElement(text: "Hello")
root.addChild(text)

let tree = ElementTree(root: root)
```

3. **生成布局树** (LayoutTree 模块)
```swift
let layoutTree = LayoutTree(elementTree: tree)
layoutTree.layout(availableSize: CGSize(width: 375, height: .greatestFiniteMagnitude))
```

4. **渲染**
```swift
class MyView: UIView {
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1.0, y: -1.0)
        layoutTree.render(in: context)
    }
}
```

### 学习路径

1. 先阅读 [src/README.md](src/README.md) 了解整体架构
2. 学习 [src/Common/README.md](src/Common/README.md) 掌握样式系统
3. 阅读 [src/ElementTree/README.md](src/ElementTree/README.md) 学习如何构建文档结构
4. 学习 [src/LayoutTree/README.md](src/LayoutTree/README.md) 理解布局计算

## 🔗 相关文档

- [总体架构](src/README.md)
- [Common 模块](src/Common/README.md)
- [ElementTree 模块](src/ElementTree/README.md)
- [LayoutTree 模块](src/LayoutTree/README.md)
- [LayoutTree 实现总结](LAYOUTTREE_SUMMARY.md)
- [ElementTree 设计文档](ElementTree.md)
- [LayoutTree 设计文档](LayoutTree.md)

## 🎉 总结

代码重组完成! 新的结构:
- ✅ 模块划分清晰
- ✅ 文件组织合理
- ✅ 文档完善
- ✅ 易于维护和扩展
- ✅ 构建通过

可以开始愉快地使用 RichView 开发富文本应用了! 🚀
