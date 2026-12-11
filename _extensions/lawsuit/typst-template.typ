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

// 中文层级标题自动编号：一级「一、」→ 二级「（一）」→ 三级「1.」→ 四级「（1）」。
// Quarto/Pandoc 的 number-sections 只能生成 1 / 1.1 / 1.1.1 阿拉伯数字，
// 因此这里用 Typst 的自定义 numbering 函数接管，序号由 counter 自动维护、逐级重置。
// 一级（文书章节名，如「事实与理由」）不参与编号，编号从二级标题开始。
#let _cn-heading-number(..nums) = {
  let n = nums.pos()
  if n.len() <= 1 { none }
  else if n.len() == 2 { numbering("一", n.at(1)) + [、] }
  else if n.len() == 3 { [（] + numbering("一", n.at(2)) + [）] }
  else if n.len() == 4 { numbering("1", n.at(3)) + [.] + h(0.25em) }
  else { [（] + numbering("1", n.at(4)) + [）] }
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
  number-headings: true,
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

  // 分级标题（标准中文编号：一、 → （一） → 1. → （1），一级章节名不编号）：
  //   一级（诉讼请求/事实与理由等）四号黑体 14pt，不编号；
  //   二级（一、二、）小四黑体 12pt；
  //   三级（（一）（二））小四楷体 12pt，与二级形成字体层级区分；
  //   四级（1. 2.）小四仿宋 12pt；
  //   五级（（1）（2））小四仿宋 12pt，与正文同字体、仅靠编号区分纵深。
  // 序号由 Typst counter 自动生成并在父级切换时重置，无需手写。
  // 一律顶格左对齐、不首行缩进，并设 sticky 防止标题落在页尾。
  set heading(numbering: if number-headings { _cn-heading-number } else { none })

  // 自定义 show 规则只渲染 it.body，会丢掉自动编号；这里显式补回编号前缀。
  let hnum(it) = context {
    if number-headings and it.numbering != none {
      _cn-heading-number(..counter(heading).at(it.location()))
    }
  }

  show heading: set align(left)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): it => block(above: 16pt, below: 8pt, sticky: true)[
    #text(font: bold-fonts, size: 14pt, weight: "regular")[#it.body]
  ]
  show heading.where(level: 2): it => block(above: 14pt, below: 6pt, sticky: true)[
    #text(font: bold-fonts, size: 12pt, weight: "regular")[#hnum(it)#it.body]
  ]
  show heading.where(level: 3): it => block(above: 10pt, below: 6pt, sticky: true)[
    #text(font: italic-fonts, size: 12pt, weight: "regular")[#hnum(it)#it.body]
  ]
  show heading.where(level: 4): it => block(above: 8pt, below: 4pt, sticky: true)[
    #text(font: body-fonts, size: 12pt, weight: "regular")[#hnum(it)#it.body]
  ]
  show heading.where(level: 5): it => block(above: 6pt, below: 3pt, sticky: true)[
    #text(font: body-fonts, size: 12pt, weight: "regular")[#hnum(it)#it.body]
  ]

  // 有序列表：Markdown 原生 delimiter 决定编号——「1.」保持默认（结构延续，与四级标题一致），
  // 「1)」由 layout.lua 映射为「1、」（列举），「(1)」映射为「（1）」。不引入全局配置或 div。
  // 无序列表保持 Typst 默认圆点，不做映射。
  set enum(indent: 2em, body-indent: 0.8em)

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