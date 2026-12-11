-- Pure Typst Quarto Lua filter for Chinese civil lawsuit layout blocks:
--   1. ::: {.noindent} ... :::
--      Disables first-line indent (party info, court salutation).
--   2. ::: {.flushright above="1.5em" spacing="14pt"} ... :::
--      Full-width right-aligned signature & date block.
--   3. ::: {.sig-row above="1em"} ... :::
--      Distributes child paragraphs horizontally on a single line (e.g., two plaintiffs side-by-side).
--   4. OrderedList delimiter mapping (pure Markdown, no custom syntax):
--      `1.` → default 1. (structural continuation);
--      `1)` → 1、 (enumeration, e.g. 诉讼请求);
--      `(1)` → （1） (fourth-level style).
--      The filter rewrites non-default delimiters to Period, suppressing Pandoc's
--      own scoped #set, then wraps each list in a scoped custom numbering block.

local function safe_len(val, fallback)
  if val and (val:match("^%-?%d+%.?%d*%a+$") or val:match("^%-?%d+%.?%d*%%$")) then
    return val
  end
  return fallback
end

function Div(el)
  if el.classes:includes("flushright") then
    local above = safe_len(el.attributes["above"], "1.5em")
    local spacing = safe_len(el.attributes["spacing"], "14pt")
    local blocks = pandoc.List({
      pandoc.RawBlock("typst", string.format(
        "#block(width: 100%%, above: %s)[#set align(right); #set par(first-line-indent: 0pt, spacing: %s)",
        above, spacing
      ))
    })
    blocks:extend(el.content)
    blocks:insert(pandoc.RawBlock("typst", "]"))
    return blocks

  elseif el.classes:includes("noindent") then
    local blocks = pandoc.List({
      pandoc.RawBlock("typst", "#block(width: 100%)[#set par(first-line-indent: 0pt)")
    })
    blocks:extend(el.content)
    blocks:insert(pandoc.RawBlock("typst", "]"))
    return blocks

  elseif el.classes:includes("sig-row") then
    local above = safe_len(el.attributes["above"], "1em")
    local inlines = pandoc.List()
    local count = 0
    for _, blk in ipairs(el.content) do
      if blk.t == "Para" or blk.t == "Plain" then
        if count > 0 then
          inlines:insert(pandoc.RawInline("typst", "#h(1fr)"))
        end
        inlines:extend(blk.content)
        count = count + 1
      end
    end
    if count > 0 then
      local blocks = pandoc.List({
        pandoc.RawBlock("typst", string.format("#block(width: 100%%, above: %s)[#set par(first-line-indent: 0pt)", above)),
        pandoc.Plain(inlines),
        pandoc.RawBlock("typst", "]"),
      })
      return blocks
    end
  end
end

-- 有序列表编号：按 Markdown 原生 delimiter 映射，无需 div 或自定义语法。
--   `1.`     → 默认 1.（结构延续，与四级标题一致）
--   `1)`     → 1、（列举，如诉讼请求）
--   `(1)`    → （1）（第四级样式）
-- Pandoc 默认会把非 Period delimiter 渲染为 `1)`/`(1)`；这里改写 delimiter 为 Period
-- 消除其自动生成的 #set enum，再用 RawBlock 包裹自定义编号，作用域局限在该 block。
function OrderedList(el)
  local delim = el.listAttributes.delimiter
  local numbering = nil
  if delim == "OneParen" then
    numbering = "1、"
  elseif delim == "TwoParens" then
    numbering = "（1）"
  end
  if numbering then
    el.listAttributes.delimiter = "Period"
    return pandoc.List({
      pandoc.RawBlock("typst", string.format('#block[#set enum(numbering: "%s")', numbering)),
      el,
      pandoc.RawBlock("typst", "]"),
    })
  end
end