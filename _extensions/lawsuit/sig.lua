-- Pure Typst Quarto shortcodes for Chinese civil lawsuit documents:
--   1. {{< sign [name_or_path] [path=...] [line=3.5cm] [width=...] [height=...] [dx=...] [dy=...] [stroke=0.5pt] [baseline=0.15em] >}}
--      Alias: {{< sig ... >}}
--      Reads optional named presets from document/project YAML metadata `signatures.<name>`.
--      When no image path is provided, gracefully renders a blank signature line for wet signing.
--   2. {{< pageref <start-label> [end-label] >}}
--      Safely resolves page number (or range `start–end` when different) without crashing on missing labels.

local function str_val(v)
  if v == nil then
    return nil
  end
  local s = pandoc.utils.stringify(v)
  s = s:gsub("^%s+", ""):gsub("%s+$", "")
  return s ~= "" and s or nil
end

local function is_valid_length(s)
  if not s then
    return false
  end
  return s:match("^%-?%d+%.?%d*%a+$") ~= nil or s:match("^%-?%d+%.?%d*%%$") ~= nil
end

local function safe_length(val, fallback, param_name)
  if val == nil then
    return fallback
  end
  if is_valid_length(val) then
    return val
  end
  if quarto and quarto.log and quarto.log.warning then
    quarto.log.warning(string.format("[lawsuit-typst] Invalid length '%s' for '%s'; falling back to '%s'.", val, param_name, fallback))
  end
  return fallback
end

local function looks_like_path(s)
  if not s then
    return false
  end
  return s:find("[/\\]") ~= nil
    or s:lower():match("%.png$") ~= nil
    or s:lower():match("%.jpe?g$") ~= nil
    or s:lower():match("%.svg$") ~= nil
    or s:lower():match("%.webp$") ~= nil
end

local function escape_typst_string(s)
  return s:gsub("\\", "/"):gsub('"', '\\"')
end

local function safe_label(s)
  if not s then
    return nil
  end
  local cleaned = s:gsub("^#", "")
  if cleaned:match("^[A-Za-z0-9_%-:.]+$") then
    return cleaned
  end
  return nil
end

local function lookup_preset(meta, name)
  if not meta or not name or not meta["signatures"] then
    return nil
  end
  local sigs = meta["signatures"]
  if type(sigs) ~= "table" then
    return nil
  end
  return sigs[name]
end

local function render_sig(args, kwargs, meta)
  local first_arg = str_val(args[1])
  local preset = nil
  local arg_path = nil

  if first_arg then
    preset = lookup_preset(meta, first_arg)
    if not preset and looks_like_path(first_arg) then
      arg_path = first_arg
    elseif not preset and quarto and quarto.log and quarto.log.warning then
      quarto.log.warning(string.format("[lawsuit-typst] Signature preset '%s' not found in YAML `signatures:`; rendering blank line.", first_arg))
    end
  end

  local explicit_line = str_val(kwargs["line"]) or (preset and str_val(preset["line"]))
  local is_compact = explicit_line ~= nil and explicit_line ~= "3.5cm"

  local line_w   = safe_length(explicit_line, "3.5cm", "line")
  local img_path = str_val(kwargs["path"]) or arg_path or (preset and str_val(preset["path"]))
  local dx       = safe_length(str_val(kwargs["dx"])       or (preset and str_val(preset["dx"])),       is_compact and "0.15cm" or "0.45cm", "dx")
  local dy       = safe_length(str_val(kwargs["dy"])       or (preset and str_val(preset["dy"])),       is_compact and "0.14cm" or "0.16cm", "dy")
  local width    = safe_length(str_val(kwargs["width"])    or (preset and str_val(preset["width"])),    is_compact and "1.9cm"  or "2.4cm",  "width")
  local height   = safe_length(str_val(kwargs["height"])   or (preset and str_val(preset["height"])),   is_compact and "0.95cm" or "1.1cm",  "height")
  local stroke   = safe_length(str_val(kwargs["stroke"])   or (preset and str_val(preset["stroke"])),   "0.5pt",  "stroke")
  local baseline = safe_length(str_val(kwargs["baseline"]) or (preset and str_val(preset["baseline"])), "0.15em", "baseline")

  local img_layer = ""
  if img_path then
    img_layer = string.format(
      '#place(bottom + left, dx: %s, dy: %s)[#image("%s", width: %s, height: %s, fit: "contain")]',
      dx, dy, escape_typst_string(img_path), width, height
    )
  end

  local typ = string.format(
    '#box(width: %s, height: 0.9em, baseline: %s)[%s#place(bottom + left)[#line(length: %s, stroke: %s)]]',
    line_w, baseline, img_layer, line_w, stroke
  )
  return pandoc.RawInline("typst", typ)
end

local function render_pageref(args)
  local start_lbl = safe_label(str_val(args[1]))
  local end_lbl = safe_label(str_val(args[2]))
  if not start_lbl then
    return pandoc.RawInline("typst", '#text(fill: red)[??]')
  end

  if end_lbl then
    local typ = string.format(
      '#context {' ..
      ' let a = query(<%s>); let b = query(<%s>);' ..
      ' if a.len() == 0 { text(fill: red)[??] }' ..
      ' else {' ..
      '  let p1 = counter(page).at(a.first().location()).first();' ..
      '  if b.len() == 0 { str(p1) }' ..
      '  else {' ..
      '   let p2 = counter(page).at(b.first().location()).first();' ..
      '   if p1 == p2 { str(p1) } else { str(p1) + "–" + str(p2) }' ..
      '  }' ..
      ' }' ..
      '}',
      start_lbl, end_lbl
    )
    return pandoc.RawInline("typst", typ)
  end

  local typ = string.format(
    '#context {' ..
    ' let hits = query(<%s>);' ..
    ' if hits.len() > 0 { str(counter(page).at(hits.first().location()).first()) }' ..
    ' else { text(fill: red)[??] }' ..
    '}',
    start_lbl
  )
  return pandoc.RawInline("typst", typ)
end

return {
  ["sign"] = render_sig,
  ["sig"] = render_sig,
  ["pageref"] = render_pageref,
}