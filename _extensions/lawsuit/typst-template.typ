// Chinese Civil Lawsuit Typst Template (quarto-lawsuit-typst)
// 适用于中国民事诉讼文书：A4、小四仿宋、约 22pt 行距、首行缩进两汉字、
// 二号华文中宋标题、四号/小四黑体分层标题、五号紧凑表格、右下角一字线宋体页码。

#let _font-stack(custom, defaults) = {
  if custom == none {
    defaults
  } else if type(custom) == array {
    custom + defaults
  } else {
    (custom,) + defaults
  }
}

#let lawsuit(
  title: none,
  subtitle: none,
  author: (),
  paper: "a4",
  margin: (top: 2.54cm, bottom: 2.54cm, left: 3.17cm, right: 3.17cm),
  fontsize: 12pt,
  leading: 10pt,
  par-spacing: 12pt,
  first-line-indent: 2em,
  page-number: true,
  mainfont: none,
  titlefont: none,
  strongfont: none,
  emphfont: none,
  footerfont: none,
  doc,
) = {
  // 跨平台 CJK 字体回退栈（Windows -> macOS -> Linux 开源 Noto / Source Han）
  // 注意：NSimSun 置于 SimSun 之前，规避 Typst 在 Windows 上错匹配 SimSun-ExtB 缺字的已知问题。
  let body-fonts = _font-stack(mainfont, (
    "Times New Roman",
    "FangSong",
    "FangSong_GB2312",
    "STFangsong",
    "FandolFang",
    "Noto Serif CJK SC",
    "Source Han Serif SC",
    "Libertinus Serif",
  ))

  let bold-fonts = _font-stack(strongfont, (
    "Times New Roman",
    "SimHei",
    "Heiti SC",
    "PingFang SC",
    "Microsoft YaHei",
    "Noto Sans CJK SC",
    "Source Han Sans SC",
  ))

  let italic-fonts = _font-stack(emphfont, (
    "Times New Roman",
    "KaiTi",
    "KaiTi_GB2312",
    "STKaiti",
    "Kaiti SC",
    "FandolKai",
    "Noto Serif CJK SC",
    "Source Han Serif SC",
  ))

  let heading-title-fonts = _font-stack(titlefont, (
    "Times New Roman",
    "STZhongsong",
    "Songti SC",
    "NSimSun",
    "SimSun",
    "Noto Serif CJK SC",
    "Source Han Serif SC",
  ))

  let page-num-fonts = _font-stack(footerfont, (
    "Times New Roman",
    "NSimSun",
    "Songti SC",
    "SimSun",
    "Noto Serif CJK SC",
    "Source Han Serif SC",
  ))

  let mono-fonts = (
    "Consolas",
    "Menlo",
    "DejaVu Sans Mono",
    "Noto Sans Mono CJK SC",
    "FangSong",
  )

  set document(
    title: if title != none { title } else { "" },
    author: author,
  )

  set page(
    paper: paper,
    margin: margin,
    footer-descent: 0.8cm,
    footer: if page-number {
      align(right)[
        #text(font: page-num-fonts, size: 10.5pt)[—#context counter(page).display()—]#h(1em)
      ]
    } else {
      none
    },
  )

  set text(
    font: body-fonts,
    size: fontsize,
    lang: "zh",
    region: "cn",
    cjk-latin-spacing: auto,
  )

  // 仿宋无真粗体：粗体映射黑体，斜体映射楷体
  show strong: set text(font: bold-fonts, weight: "regular")
  show emph: set text(font: italic-fonts, style: "normal")
  show raw: set text(font: mono-fonts, size: 0.9em)

  // 段落：约 22pt 行距（12pt 字高 + 10pt 行距），含标题后首段统一缩进两汉字
  set par(
    justify: true,
    leading: leading,
    spacing: par-spacing,
    first-line-indent: (amount: first-line-indent, all: true),
  )

  // 分级标题：一级四号黑体 (14pt)，二/三级小四黑体 (12pt)，顶格左对齐，防页尾孤立标题
  show heading: set align(left)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): it => block(above: 16pt, below: 8pt, sticky: true)[
    #text(font: bold-fonts, size: 14pt, weight: "regular")[#it.body]
  ]
  show heading.where(level: 2): it => block(above: 14pt, below: 6pt, sticky: true)[
    #text(font: bold-fonts, size: 12pt, weight: "regular")[#it.body]
  ]
  show heading.where(level: 3): it => block(above: 10pt, below: 6pt, sticky: true)[
    #text(font: bold-fonts, size: 12pt, weight: "regular")[#it.body]
  ]

  // 表格：五号字 (10.5pt)、表头黑体、紧凑清晰边框
  set table(
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(60),
    align: left + horizon,
  )
  show table: set text(size: 10.5pt)
  show table: set par(leading: 5pt, spacing: 6pt, first-line-indent: 0pt)
  show table.cell.where(y: 0): set text(font: bold-fonts, weight: "regular")

  // 文书主标题（二号华文中宋 22pt）与副标题
  if title != none {
    align(center)[
      #block(above: 0pt, below: if subtitle != none { 6pt } else { 18pt }, sticky: true)[
        #text(font: heading-title-fonts, size: 22pt, weight: "regular")[#title]
      ]
      #if subtitle != none {
        block(above: 0pt, below: 16pt, sticky: true)[
          #text(font: body-fonts, size: 14pt)[#subtitle]
        ]
      }
    ]
  }

  doc
}