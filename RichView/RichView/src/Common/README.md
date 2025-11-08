# Common - 公共模块

## 概述

Common 模块包含 RichView 框架的公共组件和工具类。

## 文件列表

### [Style.swift](Style.swift)

定义了完整的样式系统,支持 CSS 规范的样式继承和盒模型。

#### 核心功能

**1. 样式继承**

符合 CSS 规范的继承规则:

```swift
// 可继承属性
- font: UIFont           // 字体
- color: UIColor         // 文字颜色
- textDecoration: TextDecoration  // 文本装饰(下划线、删除线)
- fontStyle: FontStyle   // 字体样式(普通、斜体)

// 不可继承属性
- margin: CGFloat        // 外边距
- padding: CGFloat       // 内边距
- backgroundColor: UIColor  // 背景色
- border: Border         // 边框
```

**2. 盒模型**

完整的 CSS 盒模型实现:

```swift
let style = Style()

// Margin (外边距)
style.marginTop = 10
style.marginRight = 20
style.marginBottom = 10
style.marginLeft = 20
style.margin(10)  // 便捷方法,设置所有方向

// Padding (内边距)
style.paddingTop = 5
style.paddingRight = 10
style.paddingBottom = 5
style.paddingLeft = 10
style.padding(5)  // 便捷方法,设置所有方向

// 计算属性
let horizontal = style.horizontalMargin  // left + right
let vertical = style.verticalPadding     // top + bottom
```

**3. 视觉效果**

```swift
// 背景色
style.backgroundColor = .white

// 圆角
style.cornerRadius = 8

// 边框
style.borderColor = .gray
style.borderWidth = 1
```

**4. 文本样式**

```swift
// 字体
style.font = UIFont.systemFont(ofSize: 16)

// 颜色
style.color = .black

// 文本装饰
style.textDecoration = .underline   // 下划线
style.textDecoration = .lineThrough // 删除线

// 字体样式
style.fontStyle = .italic  // 斜体
```

**5. 尺寸约束**

```swift
// 显式尺寸
style.width = 100
style.height = 50

// 最小/最大尺寸
style.minWidth = 50
style.maxWidth = 200
style.minHeight = 20
style.maxHeight = 100
```

#### 样式解析

`resolved(withParent:)` 方法实现样式继承:

```swift
let parentStyle = Style()
parentStyle.font = UIFont.systemFont(ofSize: 20)
parentStyle.color = .red

let childStyle = Style()
childStyle.color = .blue  // 覆盖父元素的颜色

// 解析样式
let resolved = childStyle.resolved(withParent: parentStyle)
// resolved.font -> 继承自 parent (20pt)
// resolved.color -> 使用自己的值 (.blue)
```

#### 枚举定义

**TextDecoration**
```swift
public enum TextDecoration {
    case none
    case underline    // 下划线
    case lineThrough  // 删除线
}
```

**FontStyle**
```swift
public enum FontStyle {
    case normal
    case italic  // 斜体
}
```

## 使用示例

```swift
import RichView

// 创建样式
let style = Style()

// 字体和颜色
style.font = UIFont.systemFont(ofSize: 16)
style.color = .black

// 盒模型
style.padding(16)
style.marginBottom = 12

// 背景和边框
style.backgroundColor = .white
style.cornerRadius = 8
style.borderColor = .lightGray
style.borderWidth = 1

// 文本装饰
style.textDecoration = .underline

// 应用到元素
let element = BlockElement(style: style)
```

## 继承规则详解

### 可继承属性(Inheritable Properties)

这些属性会自动从父元素继承到子元素:

1. **font** - 影响文本排版和行高
2. **color** - 文字颜色
3. **textDecoration** - 下划线、删除线
4. **fontStyle** - 斜体样式

**为什么可继承?**
- 这些属性影响文本的视觉呈现
- 子元素通常希望保持与父元素一致的文本样式
- 符合 CSS 规范和用户直觉

### 不可继承属性(Non-inheritable Properties)

这些属性不会从父元素继承:

1. **margin** - 外边距(元素间距)
2. **padding** - 内边距(内容间距)
3. **backgroundColor** - 背景色
4. **border** - 边框
5. **width/height** - 显式尺寸

**为什么不可继承?**
- 这些属性定义元素自身的盒模型
- 每个元素应该有独立的布局控制
- 继承这些属性会导致布局混乱

## 设计理念

Style 模块的设计遵循以下原则:

1. **CSS 兼容性**: 尽可能遵循 CSS 规范,降低学习成本
2. **类型安全**: 使用 Swift 的类型系统保证样式值的正确性
3. **便捷性**: 提供便捷方法(如 `margin()`, `padding()`)简化常见操作
4. **可扩展性**: 易于添加新的样式属性

## 与其他模块的关系

```
Style (样式定义)
    ↓
Element (应用样式到元素)
    ↓
Layout (根据样式计算布局)
    ↓
Render (根据样式渲染)
```

## 参考资料

- [CSS 继承规范](https://developer.mozilla.org/en-US/docs/Web/CSS/inheritance)
- [CSS 盒模型](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_Box_Model)
