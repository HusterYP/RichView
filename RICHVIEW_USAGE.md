# RichView - 富文本渲染视图

## 概述

RichView 是 RichView 框架的主要用户接口,是一个自定义的 UIView,负责将 ElementTree 渲染为富文本内容。

## 特性

- ✅ 简单易用的 API
- ✅ 支持子线程布局 (off-main-thread layout)
- ✅ 自动处理坐标系转换
- ✅ 支持 Auto Layout
- ✅ 性能优化的渲染流程

## 基本使用

### 快速开始

```swift
import RichView

// 1. 创建 ElementTree
let root = BlockElement()
root.style.padding(16)
root.addChild(TextElement(text: "Hello, world!"))

let elementTree = ElementTree(root: root)

// 2. 创建 RichView
let richView = RichView()
richView.elementTree = elementTree

// 3. 执行布局
let size = richView.layout(view.bounds.width)

// 4. 设置 frame 并添加到视图
richView.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: size.height)
view.addSubview(richView)
```

## API 文档

### 初始化

```swift
// 使用代码创建
let richView = RichView()

// 从 Storyboard/XIB 创建
let richView = RichView(coder: coder)
```

### 核心属性

#### `elementTree: ElementTree?`

要渲染的元素树。设置后会触发重新布局。

```swift
richView.elementTree = myElementTree
// 自动触发 setNeedsLayout()
```

### 核心方法

#### `layout(_:) -> CGSize`

执行布局计算并返回所需尺寸。

**重要**: 此方法可以在子线程调用,实现离主线程布局和算高。

```swift
public func layout(_ preferWidth: CGFloat) -> CGSize
```

**参数**:
- `preferWidth`: 首选宽度 (通常是容器的宽度)

**返回值**:
- 渲染内容所需的尺寸

**示例**:

```swift
// 主线程布局
let size = richView.layout(view.bounds.width)
richView.frame.size = size

// 子线程布局 (用于列表预算高)
DispatchQueue.global(qos: .userInitiated).async {
    let size = richView.layout(cellWidth)

    DispatchQueue.main.async {
        richView.frame.size = size
        // 触发重绘已在 layout() 中自动处理
    }
}
```

## 使用场景

### 1. 简单富文本显示

```swift
class MyViewController: UIViewController {
    let richView = RichView()

    override func viewDidLoad() {
        super.viewDidLoad()

        // 创建内容
        let tree = createContent()
        richView.elementTree = tree

        // 布局
        let size = richView.layout(view.bounds.width)
        richView.frame = CGRect(x: 0, y: 100, width: view.bounds.width, height: size.height)

        view.addSubview(richView)
    }
}
```

### 2. UITableView/UICollectionView Cell

使用子线程预算高优化性能:

```swift
class RichTextCell: UITableViewCell {
    let richView = RichView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(richView)
    }

    func configure(with elementTree: ElementTree) {
        richView.elementTree = elementTree

        // 同步布局 (如果已经预算过高,这会很快)
        let size = richView.layout(contentView.bounds.width)
        richView.frame.size = size
    }

    // 子线程预算高
    static func calculateHeight(for elementTree: ElementTree, width: CGFloat) -> CGFloat {
        let richView = RichView()
        richView.elementTree = elementTree
        let size = richView.layout(width)
        return size.height
    }
}

// 在 ViewController 中
override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    let elementTree = dataSource[indexPath.row]
    return RichTextCell.calculateHeight(for: elementTree, width: tableView.bounds.width)
}
```

### 3. 自适应高度 (Auto Layout)

```swift
class MyView: UIView {
    let richView = RichView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    private func setup() {
        addSubview(richView)

        richView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            richView.topAnchor.constraint(equalTo: topAnchor),
            richView.leadingAnchor.constraint(equalTo: leadingAnchor),
            richView.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // RichView 会在 layoutSubviews 中自动调用 layout()
        // 利用 intrinsicContentSize 支持 Auto Layout
    }
}
```

### 4. 动态内容更新

```swift
class LiveContentView: UIView {
    let richView = RichView()

    func updateContent(_ newTree: ElementTree) {
        // 设置新内容
        richView.elementTree = newTree

        // 重新布局
        let size = richView.layout(bounds.width)

        // 动画更新尺寸
        UIView.animate(withDuration: 0.3) {
            self.richView.frame.size = size
        }
    }
}
```

## 内部工作流程

```
用户设置 elementTree
    ↓
setNeedsLayout() 被调用
    ↓
layoutSubviews() 被触发
    ↓
layout(_:) 执行
    ├─ 创建 LayoutTree
    ├─ 执行布局计算
    ├─ 创建 RenderTree
    └─ 触发 setNeedsDisplay()
    ↓
draw(_:) 被触发
    ├─ 翻转坐标系 (CoreText)
    └─ renderTree.render(in: context)
```

## 线程安全

### 可以在子线程调用

- ✅ `layout(_:)` - 布局计算 (无 UI 操作)

### 必须在主线程调用

- ❌ 设置 `elementTree`
- ❌ 添加到视图层级 (`addSubview`)
- ❌ 修改 `frame`

**最佳实践**:

```swift
// ✅ 正确: 子线程计算,主线程更新 UI
DispatchQueue.global().async {
    // 子线程: 布局计算
    let size = richView.layout(width)

    DispatchQueue.main.async {
        // 主线程: 更新 UI
        richView.frame.size = size
    }
}

// ❌ 错误: 主线程设置 elementTree
DispatchQueue.global().async {
    richView.elementTree = newTree  // 崩溃!
}
```

## 性能优化建议

### 1. 预算高

在列表滚动前预先计算高度:

```swift
// 在后台线程计算所有高度
DispatchQueue.global().async {
    let heights = self.dataSource.map { tree in
        RichView().layout(width).height
    }

    DispatchQueue.main.async {
        self.cachedHeights = heights
        self.tableView.reloadData()
    }
}
```

### 2. 复用 RichView 实例

```swift
class RichTextCell: UITableViewCell {
    // ✅ 复用同一个 RichView 实例
    let richView = RichView()

    func configure(with tree: ElementTree) {
        richView.elementTree = tree
        let size = richView.layout(bounds.width)
        richView.frame.size = size
    }
}
```

### 3. 避免频繁更新

```swift
// ❌ 避免: 频繁设置 elementTree
func updateText(_ text: String) {
    let tree = createTree(text)
    richView.elementTree = tree  // 触发完整的布局和渲染
}

// ✅ 推荐: 批量更新
func updateMultipleTexts(_ texts: [String]) {
    let tree = createTree(texts)
    richView.elementTree = tree  // 只触发一次
}
```

## 坐标系处理

RichView 自动处理 CoreText 和 UIKit 的坐标系差异:

```swift
// 在 draw(_:) 中自动翻转
public override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }

    // CoreText 使用左下角原点,UIKit 使用左上角原点
    context.translateBy(x: 0, y: bounds.height)
    context.scaleBy(x: 1.0, y: -1.0)

    renderTree.render(in: context)
}
```

用户无需关心坐标系问题,RichView 会自动处理。

## 调试技巧

### 1. 打印渲染树

```swift
richView.elementTree = tree
let size = richView.layout(view.bounds.width)

// 打印内部结构 (需要扩展 RichView)
print(richView.debugDescription)
```

### 2. 可视化边框

```swift
extension RichView {
    func enableDebugBorders() {
        layer.borderColor = UIColor.red.cgColor
        layer.borderWidth = 1
    }
}
```

### 3. 性能分析

```swift
let start = CFAbsoluteTimeGetCurrent()
let size = richView.layout(width)
let duration = CFAbsoluteTimeGetCurrent() - start
print("Layout took \(duration * 1000)ms")
```

## 与其他组件的关系

```
用户代码
    ↓
RichView (公共 API)
    ↓
ElementTree (语义结构)
    ↓
LayoutTree (布局计算)
    ↓
RenderTree (渲染)
    ↓
屏幕显示
```

RichView 是唯一需要直接使用的公共 API,封装了所有内部复杂性。

## 完整示例

```swift
import UIKit
import RichView

class RichTextViewController: UIViewController {

    let richView = RichView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        // 创建富文本内容
        let content = createRichContent()
        richView.elementTree = content

        // 布局并添加到视图
        let size = richView.layout(view.bounds.width)
        richView.frame = CGRect(x: 0, y: 100, width: view.bounds.width, height: size.height)
        richView.backgroundColor = .white

        view.addSubview(richView)
    }

    func createRichContent() -> ElementTree {
        let root = BlockElement()
        root.style.padding(16)
        root.style.font = UIFont.systemFont(ofSize: 16)

        // 标题
        let title = BlockElement()
        title.style.font = UIFont.boldSystemFont(ofSize: 24)
        title.style.marginBottom = 12
        title.addChild(TextElement(text: "富文本标题"))

        // 段落
        let paragraph = BlockElement()
        paragraph.style.marginBottom = 8

        paragraph.addChild(TextElement(text: "这是一段"))

        let highlight = InlineElement()
        highlight.style.backgroundColor = .yellow
        highlight.style.padding(2)
        highlight.addChild(TextElement(text: "高亮"))

        paragraph.addChild(highlight)
        paragraph.addChild(TextElement(text: "的文本。"))

        root.addChild(title)
        root.addChild(paragraph)

        return ElementTree(root: root)
    }
}
```

## 参考资料

- [设计文档: RenderTree.md](../../../RenderTree.md)
- [RenderTree 模块文档](RenderTree/README.md)
- [LayoutTree 模块文档](LayoutTree/README.md)
- [ElementTree 模块文档](ElementTree/README.md)
