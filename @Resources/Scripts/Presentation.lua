-- Presentation helpers: pure text formatting for telemetry bars and transmission
-- rows. No Rainmeter calls. Output is ASCII unless the unicode bar style is chosen.

local Presentation = {}

-- Fixed skin width in character columns (matches the Phase 1 layout).
Presentation.COLUMNS = 60

-- Bar fill and empty glyphs. Unicode uses U+2588 and U+2591 written as UTF-8 byte escapes
-- so this file stays ASCII-only. ASCII uses '=' and '.'. Do not use '#' here: bar text is
-- written with !SetOption, which resolves #Name# patterns, so '#' characters break the bars.
Presentation.BAR_STYLES = {
  unicode = { fill = "\226\150\136", empty = "\226\150\145" },
  ascii = { fill = "=", empty = "." },
}

-- Colour variable names (from Variables.inc) used per transmission category.
Presentation.CATEGORY_COLOR = {
  SYS = "ColSecondary",
  DIA = "ColSecondary",
  MNT = "ColSecondary",
  COM = "ColSecondary",
  MEM = "ColSecondary",
  WRN = "ColWarning",
  ERR = "ColCritical",
  ["???"] = "ColPersonal",
  USR = "ColPrimary",
}

local function clamp(value, low, high)
  if value < low then return low end
  if value > high then return high end
  return value
end

-- Returns a bar of `cells` glyphs with round(percent * cells / 100) filled cells.
function Presentation.bar(percent, cells, style)
  local pct = clamp(math.floor(percent + 0.5), 0, 100)
  local filled = math.floor(pct * cells / 100 + 0.5)
  return string.rep(style.fill, filled) .. string.rep(style.empty, cells - filled)
end

-- Builds one telemetry row: label padded to labelWidth, bar, then percent.
-- Example: "COGNITION    [############........] 62%"
function Presentation.telemetry_line(label, percent, cells, style, labelWidth)
  local padding = labelWidth - #label
  if padding < 1 then padding = 1 end
  local pct = clamp(math.floor(percent + 0.5), 0, 100)
  return label .. string.rep(" ", padding)
    .. "[" .. Presentation.bar(pct, cells, style) .. "] "
    .. string.format("%d%%", pct)
end

-- Splits text into lines of at most `width` characters at word boundaries.
-- Text that already fits is returned unchanged, so aligned columns keep their spacing.
-- Words longer than `width` are hard-split. Always returns at least one line.
function Presentation.wrap(text, width)
  if #text <= width then return { text } end
  local lines = {}
  local line = ""
  for word in text:gmatch("%S+") do
    while #word > width do
      if line ~= "" then
        lines[#lines + 1] = line
        line = ""
      end
      lines[#lines + 1] = word:sub(1, width)
      word = word:sub(width + 1)
    end
    if line == "" then
      line = word
    elseif #line + 1 + #word <= width then
      line = line .. " " .. word
    else
      lines[#lines + 1] = line
      line = word
    end
  end
  if line ~= "" then lines[#lines + 1] = line end
  if #lines == 0 then lines[1] = "" end
  return lines
end

-- Formats one transmission entry into display rows.
-- entry: { stamp = "HH:MM:SS", category = "SYS", text = "..." }
-- First row: "HH:MM:SS [SYS] text...". Continuation rows are indented under the text.
-- Returns an array of { text = string, colorVar = string }.
function Presentation.entry_lines(entry)
  local prefix = entry.stamp .. " [" .. entry.category .. "] "
  local indent = string.rep(" ", #prefix)
  local colorVar = Presentation.CATEGORY_COLOR[entry.category] or "ColSecondary"
  local parts = Presentation.wrap(entry.text, Presentation.COLUMNS - #prefix)
  local rows = {}
  for i, part in ipairs(parts) do
    local lead = (i == 1) and prefix or indent
    rows[#rows + 1] = { text = lead .. part, colorVar = colorVar }
  end
  return rows
end

-- Returns exactly `rows` display rows from the history, newest at the bottom.
-- Unused rows at the top are blank so every pool meter is always written.
function Presentation.visible_rows(history, rows)
  local all = {}
  for _, entry in ipairs(history) do
    for _, row in ipairs(Presentation.entry_lines(entry)) do
      all[#all + 1] = row
    end
  end
  local out = {}
  for i = math.max(1, #all - rows + 1), #all do
    out[#out + 1] = all[i]
  end
  while #out < rows do
    table.insert(out, 1, { text = "", colorVar = "ColSecondary" })
  end
  return out
end

return Presentation
