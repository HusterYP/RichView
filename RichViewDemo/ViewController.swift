//
//  ViewController.swift
//  RichViewDemo
//
//  Created by Ping on 11/2/25.
//

import UIKit
import RichView

class ViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let elementTree = createSampleTree()
        let richView = RichView()
        richView.elementTree = elementTree
        let size = richView.layout(view.bounds.width)
        richView.frame = CGRect(x: 0, y: 100, width: view.bounds.width, height: size.height)
        richView.backgroundColor = .white
        view.addSubview(richView)
    }

    func createSampleTree() -> ElementTree {
        let rootStyle = Style()
        rootStyle.font = UIFont.systemFont(ofSize: 16)
        rootStyle.color = .black
        rootStyle.padding(16)
        let root = BlockElement(style: rootStyle)

        // MARK: - 一、晨光初照
        do {
            let style = Style()
            style.font = UIFont.systemFont(ofSize: 30, weight: .bold)
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let text = TextElement(text: "一、晨光初照")
            text.style.color = .red
            block.addChild(text)
            root.addChild(block)
        }

        // MARK: - 段落 1
        do {
            let style = Style()
            style.font = UIFont.systemFont(ofSize: 16)
            style.marginBottom = 12
            let block = BlockElement(style: style)

            // **山雾**
            let bold = TextElement(text: "山雾")
            bold.style.font = UIFont.systemFont(ofSize: 16, weight: .bold)
            block.addChild(bold)

            // 普通文本 + *轻纱*
            let text1 = TextElement(text: " 如 ")
            block.addChild(text1)

            let italic = TextElement(text: "轻纱(Light gauze)")
            italic.style.fontStyle = .italic
            block.addChild(italic)

            let text2 = TextElement(text: "，缠绕在松针之间。")
            block.addChild(text2)

            root.addChild(block)
        }

        // MARK: - 段落 2
        do {
            let style = Style()
            style.font = UIFont.systemFont(ofSize: 16)
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let text = TextElement(text: "远处的山顶上，")
            text.style.textDecoration = .underline
            block.addChild(text)

            let text1 = TextElement(text: "第一缕阳光 ")
            text1.style.textDecoration = .lineThrough
            block.addChild(text1)

            let bold = TextElement(text: "刺破云层")
            bold.style.font = UIFont.systemFont(ofSize: 24, weight: .bold)
            block.addChild(bold)

            let text2 = TextElement(text: "，照亮了我脚边的青苔。")
            block.addChild(text2)

            root.addChild(block)
        }

        // MARK: - 引用段落
        do {
            let style = Style()
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let attachmentView = UIView()
            attachmentView.backgroundColor = .lightGray
            let line = AttachmentElement(
                content: ViewAttachment(view: attachmentView, size: CGSize(width: 2, height: 20))
            )

            let text = TextElement(text: "“山在远处不语，但风替它说话。”")
            text.style.color = .lightGray
            let inline = InlineBlockElement()
            inline.style.paddingLeft = 10
            inline.addChild(text)

            block.addChild(line)
            block.addChild(inline)
            root.addChild(block)
        }

        // MARK: - 段落 3
        do {
            let style = Style()
            style.font = UIFont.systemFont(ofSize: 16)
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let text = TextElement(text: "行走在林间小径，脚下是碎石与落叶的交响。")
            block.addChild(text)
            root.addChild(block)
        }

        do {
            let block = BlockElement()
            block.style.backgroundColor = .blue
            block.style.height = 1
            block.style.marginBottom = 12
            root.addChild(block)
        }

        // MARK: - 二、溪水与石
        do {
            let style = Style()
            style.font = UIFont.systemFont(ofSize: 30, weight: .bold)
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let text = TextElement(text: "二、溪水与石")
            text.style.color = .red
            block.addChild(text)
            root.addChild(block)
        }

        do {
            let style = Style()
            style.font = UIFont.systemFont(ofSize: 16)
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let attachmentView = UIImageView(image: UIImage(named: "icon"))
            let icon = AttachmentElement(
                content: ViewAttachment(view: attachmentView, size: CGSize(width: 50, height: 50))
            )

            let text = TextElement(text: "我坐在溪边，看着水流冲刷过的圆石。")

            block.addChild(icon)
            block.addChild(text)
            root.addChild(block)
        }

        do {
            let style = Style()
            style.marginBottom = 12
            let block = BlockElement(style: style)

            let text = TextElement(text: "我坐在溪边，看着水流冲刷过的圆石。那一瞬间，我想到了 人生的打磨。风穿过松林，发出「嗖嗖」声。这声音，不是喧嚣，而是节奏。也许，生活就是这样：忙碌时像疾风；宁静时像轻雨；而我，只是其中的一粒尘埃。")
            block.addChild(text)

            root.addChild(block)
        }

        return ElementTree(root: root)
    }
}

