# quarto-lawsuit-typst

面向中国民事诉讼文书的纯 **Typst** [Quarto](https://quarto.org/) 格式扩展。无需安装数 GB 的 TeX Live，开箱即用、秒级编译出稿。

## 渲染效果预览

[点击查看完整样本 PDF（examples/template.pdf）](examples/template.pdf)

| 第 1 页：起诉状正文、表格与右对齐压线签名 | 第 2 页：两端对齐并排签名行 |
| :---: | :---: |
| ![第 1 页预览](examples/preview-1.png) | ![第 2 页预览](examples/preview-2.png) |

## 版式特性

- **标准页面与字体**：A4 纸张（上下 `2.54cm`、左右 `3.17cm`），正文小四（`12pt`）仿宋 + 西文 Times New Roman、约 `22pt` 行距、首行缩进两汉字（含标题后首段）。
- **智能字重映射**：加粗自动映射黑体（`SimHei`），斜体自动映射楷体（`KaiTi`），主标题二号华文中宋（`22pt`）居中，一/二级标题四号/小四黑体顶格。
- **跨平台 CJK 字体回退栈**：内置 Windows → macOS → Linux 开源字体（`Noto Serif/Sans CJK SC`、`Source Han Serif/Sans SC`）回退链，并将 `NSimSun` 置于 `SimSun` 之前，规避 Windows 下 `SimSun-ExtB` 缺字问题。
- **压线透明电子签名**：提供 `{{< sign >}}` / `{{< sig >}}` 短代码，支持 YAML 命名预设、直接传路径或降级为空白手签线，笔画自然跨过底线。
- **动态证据页码**：提供 `{{< pageref >}}` 短代码，支持单页与起止页码区间（如 `1–2`），锚点缺失时安全降级为红色 `??` 而不中断编译。
- **原生布局块**：`::: {.noindent}`（当事人信息/法院抬头）、`::: {.flushright}`（右对齐落款区）、`::: {.sig-row}`（左右并排签名行）。

## 安装与使用

### 1. 创建新文书项目（推荐）

```bash
quarto use template tanchangde/quarto-lawsuit-typst
```

### 2. 添加到已有 Quarto 项目

```bash
quarto add tanchangde/quarto-lawsuit-typst
```

### 3. 编写与渲染

在 `.qmd` 文档头部指定 `format: lawsuit-typst` 后运行 `quarto render your-doc.qmd` 即可生成 PDF。完整示例见 [template.qmd](template.qmd)。

## YAML 配置项

| 字段 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `papersize` | `a4` | 纸张大小 |
| `margin` | `2.54cm` / `3.17cm` | 上下 / 左右页边距 |
| `fontsize` | `12pt` | 正文字号（小四） |
| `leading` | `10pt` | 行间距（与 `12pt` 字高合计约 `22pt`） |
| `par-spacing` | `12pt` | 段落间距 |
| `first-line-indent` | `2em` | 首行缩进 |
| `hide-page-number` | `false` | 设为 `true` 可关闭右下角 `—1—` 页码 |
| `mainfont` / `titlefont` / `strongfont` / `emphfont` / `footerfont` | 内置回退栈 | 自定义优先字体 |
| `signatures.<name>` | 无 | 定义命名签名预设（`path`、`dx`、`dy`、`width`、`height`、`line`、`stroke`、`baseline`） |

## 短代码与布局块速查

- **命名预设签名**：`{{< sign plaintiff1 >}}`
- **直接传路径签名**：`{{< sign "assets/sample-signature.png" line=2.2cm >}}`
- **空白手签线**：`{{< sign >}}` 或 `{{< sign line=2.2cm >}}`
- **动态页码 / 区间**：`{{< pageref sec-facts >}}`、`{{< pageref sec-facts sec-ev-end >}}`
- **顶格信息块**：`::: {.noindent} ... :::`
- **右对齐落款块**：`::: {.flushright above="1.5em" spacing="14pt"} ... :::`
- **左右并排签名行**：`::: {.sig-row above="1em"}` 内放两个段落即可两端对齐

## 准备透明签名图

为保证 `{{< sign >}}` 渲染出自然压线的电子签名，建议使用**透明背景、紧裁白边**的签名图片（不依赖在线抠图，优先本地处理以保护个人签字隐私）：

- **图片规范**：
  - **透明背景 PNG（或 SVG）**：`{{< sign >}}` 会将签名叠放在底线上，不透明白底会遮挡签名底线。
  - **紧裁四周留白**：图片按 `fit: "contain"` 缩放至盒内（默认约 `2.4cm × 1.1cm`，紧凑行约 `1.9cm × 0.95cm`），四周留白过多会导致实际字迹偏小。
  - **建议尺寸**：宽度约 `600–1200 px`，兼顾打印清晰度与 PDF 体积。
- **常用准备方式**：
  - **手写直出**：在平板或手机手写应用（如备忘录、GoodNotes、Procreate 等）书写后，直接导出透明背景 PNG 并裁剪多余白边。
  - **白纸拍照 + 本地去背**：用黑色签字笔在白纸上书写，在均匀光线下正上方拍清，使用系统自带抠图、WPS 电子签名或本地图像工具去白底并裁边（不建议将真实手写签名上传到不可信的在线抠图网站）。
- **开发者本地命令行示例（可选，ImageMagick 7）**：

```bash
magick raw-sig.jpg -colorspace Gray -level 15%,80% -fuzz 15% -transparent white -trim +repage sig.png
```

  若纸面阴影偏重，可适当调低 `-level` 上限（如 `70%`）或提高 `-fuzz`；若需保留蓝黑笔色，去掉 `-colorspace Gray` 即可。

- **落位微调与隐私提示**：
  - 若签名字迹相对底线偏高/偏低或偏左/偏右，可在 YAML `signatures.<name>` 或短代码参数中微调 `dx`、`dy`、`width`、`height`。
  - 公开或多人协作仓库建议将真实签名图片路径加入 `.gitignore`，避免随代码库泄露。

## License

[MIT](LICENSE)