-- TERMINUS static layout validator (Phase 1).
-- Standalone Lua 5.1. Reads TERMINUS.ini and @Resources/Variables.inc only.
-- Run from the TERMINUS folder:  lua Tests\test_layout.lua
-- Exit code 0 = all checks passed, 1 = at least one check failed.
--
-- Assumption: Consolas renders every allowed character (ASCII printable, box
-- drawing U+2500-U+257F, block elements U+2580-U+259F) at one column width.
-- This is a static check; actual rendering must be verified manually in Rainmeter.

local COLUMNS = 60
local BAR_CELLS = 20

local ROOT = (arg and arg[0] or ""):match("^(.*)[/\\]Tests[/\\][^/\\]*$") or "."
local INI_PATH = ROOT .. "/TERMINUS.ini"
local VARS_PATH = ROOT .. "/@Resources/Variables.inc"

local MODES = {
  unicode = { fill = 0x2588, empty = 0x2591 },
  ascii   = { fill = 0x23, empty = 0x2E },
}

local BOX_KEYS = { "G_BoxTop", "G_Title", "G_Subtitle", "G_BoxBottom",
  "G_SepIntegrity", "G_SepBuffer", "G_SepRule" }
local BAR_EXPECTED = { G_BarCog = 62, G_BarMem = 24, G_BarStr = 79, G_BarCom = 91 }
local ALLOWED_METERS = { String = true }
local LEAD = { [2] = 0xC0, [3] = 0xE0, [4] = 0xF0 }
local ROW_PATTERN = "^%(%(#LayoutTop#%+(%d+)%*#LineH#%)%*#UIScale#%)$"

-- ---------------------------------------------------------------- helpers

local function read_file(path)
  local f, err = io.open(path, "rb")
  if not f then error("cannot open " .. path .. " (" .. tostring(err) .. ")", 0) end
  local data = f:read("*a")
  f:close()
  return (data:gsub("^\239\187\191", ""))
end

local function split_lines(text)
  local lines = {}
  for raw in (text .. "\n"):gmatch("([^\n]*)\n") do
    lines[#lines + 1] = (raw:gsub("\r$", ""))
  end
  return lines
end

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Decodes UTF-8 into a list of code points. Lua 5.1 has no utf8 library.
local function codepoints(s)
  local out, i, n = {}, 1, #s
  while i <= n do
    local b = s:byte(i)
    local len
    if b < 0x80 then len = 1
    elseif b >= 0xC0 and b < 0xE0 then len = 2
    elseif b >= 0xE0 and b < 0xF0 then len = 3
    elseif b >= 0xF0 and b < 0xF8 then len = 4
    else error(("invalid UTF-8 lead byte at offset %d"):format(i), 0) end
    local cp = b
    if len > 1 then
      cp = b - LEAD[len]
      for k = 1, len - 1 do
        local c = s:byte(i + k)
        if not c or c < 0x80 or c > 0xBF then
          error(("invalid UTF-8 continuation at offset %d"):format(i + k), 0)
        end
        cp = cp * 64 + (c - 0x80)
      end
    end
    out[#out + 1] = cp
    i = i + len
  end
  return out
end

local function is_allowed(cp)
  return (cp >= 0x20 and cp <= 0x7E) or (cp >= 0x2500 and cp <= 0x259F)
end

local function check_allowed(text, where)
  for _, cp in ipairs(codepoints(text)) do
    if not is_allowed(cp) then
      error(("%s: disallowed character U+%04X"):format(where, cp), 0)
    end
  end
end

-- Parses Variables.inc. Active G_ lines go in `active`; commented ;G_ lines
-- (the ASCII alternatives) go in `alternate`.
local function parse_variables(text)
  local active, alternate = {}, {}
  for _, line in ipairs(split_lines(text)) do
    local key, value = line:match("^([%w_]+)=(.*)$")
    if key then
      active[key] = value
    else
      key, value = line:match("^;(G_[%w_]+)=(.*)$")
      if key then alternate[key] = value end
    end
  end
  return active, alternate
end

-- Variables.inc can activate either glyph set, so each set is identified by its
-- content (the Unicode set contains non-ASCII bytes) rather than by position.
local function has_non_ascii(vars)
  for _, v in pairs(vars) do
    if v:find("[\128-\255]") then return true end
  end
  return false
end

local function mode_vars(active, alternate, mode)
  for k in pairs(alternate) do
    if active[k] == nil then error("alternate without active line: " .. k, 0) end
  end
  local unicode_set, ascii_set = active, alternate
  if not has_non_ascii(active) then unicode_set, ascii_set = alternate, active end
  local src = (mode == "unicode") and unicode_set or ascii_set
  local vars = {}
  for k, v in pairs(active) do
    if not k:match("^G_") then vars[k] = v end
  end
  for k, v in pairs(src) do vars[k] = v end
  return vars
end

local function resolve(text, vars, where)
  local out = text:gsub("#([%w_]+)#", function(name)
    local v = vars[name]
    if v == nil then error(where .. ": undefined variable #" .. name .. "#", 0) end
    return v
  end)
  return out
end

-- Parses the INI. Returns sections keyed by name (options as key/value strings).
local function parse_ini(text)
  local sections, current = {}, nil
  for _, line in ipairs(split_lines(text)) do
    local sec = line:match("^%[([^%]]+)%]%s*$")
    if sec then
      if sections[sec] then error("duplicate section [" .. sec .. "]", 0) end
      sections[sec] = {}
      current = sec
    elseif current and line:match("%S") and not line:match("^%s*;") then
      local key, value = line:match("^([^=]+)=(.*)$")
      if key then
        key = trim(key)
        if sections[current][key] ~= nil then
          error("duplicate option " .. key .. " in [" .. current .. "]", 0)
        end
        sections[current][key] = value
      end
    end
  end
  return sections
end

-- Looks up an option on a section, falling back to its @Inherit parents.
-- Later parents override earlier ones, so search from the last parent back.
local function effective(sections, name, key)
  local sec = sections[name]
  if sec[key] ~= nil then return sec[key] end
  local parents = sec["@Inherit"]
  if parents then
    local list = {}
    for p in parents:gmatch("[^|]+") do list[#list + 1] = trim(p) end
    for i = #list, 1, -1 do
      local parent = sections[list[i]]
      if not parent then error(name .. ": @Inherit references missing section [" .. list[i] .. "]", 0) end
      if parent[key] ~= nil then return parent[key] end
    end
  end
  return nil
end

-- ---------------------------------------------------------------- load

local ini_text = read_file(INI_PATH)
local vars_text = read_file(VARS_PATH)
local active, alternate = parse_variables(vars_text)
local sections = parse_ini(ini_text)

-- ---------------------------------------------------------------- tests

local passed, failed = 0, 0

local function test(name, fn)
  local ok, err = pcall(fn)
  if ok then
    passed = passed + 1
    print("PASS  " .. name)
  else
    failed = failed + 1
    print("FAIL  " .. name .. "\n      " .. tostring(err))
  end
end

local function eq(actual, expected, msg)
  if actual ~= expected then
    error((msg or "") .. " expected " .. tostring(expected) .. ", got " .. tostring(actual), 0)
  end
end

-- Rainmeter reads a file as Windows-1252 unless it starts with a UTF-8 BOM,
-- which turns box-drawing glyphs into mojibake. Any file with non-ASCII bytes
-- must therefore begin with the BOM EF BB BF.
test("files containing non-ASCII glyphs are saved as UTF-8 with BOM", function()
  for _, path in ipairs({ INI_PATH, VARS_PATH }) do
    local f = assert(io.open(path, "rb"))
    local raw = f:read("*a")
    f:close()
    if raw:find("[\128-\255]") then
      eq(raw:sub(1, 3), "\239\187\191", path .. " BOM:")
    end
  end
end)

-- Helper self-tests
test("codepoint decoding handles ASCII, box drawing, and block elements", function()
  local cps = codepoints("A\226\149\144\226\150\136\226\150\145")
  eq(#cps, 4, "count")
  eq(cps[2], 0x2550, "box drawing U+2550")
  eq(cps[3], 0x2588, "full block U+2588")
  eq(cps[4], 0x2591, "light shade U+2591")
end)

test("codepoint decoding rejects malformed UTF-8", function()
  local ok = pcall(codepoints, "\255")
  eq(ok, false, "malformed byte should fail")
end)

test("character whitelist rejects emoji and accepts glyphs", function()
  eq(is_allowed(0x1F600), false, "emoji")
  eq(is_allowed(0x2550), true, "box drawing")
  eq(is_allowed(0x41), true, "ASCII")
end)

-- Variables
test("every active G_ glyph line has an ASCII alternative and vice versa", function()
  for k in pairs(active) do
    if k:match("^G_") then
      if alternate[k] == nil then error("missing ASCII alternative for " .. k, 0) end
    end
  end
  for k in pairs(alternate) do
    if active[k] == nil then error("ASCII alternative without active line: " .. k, 0) end
  end
end)

test("all required glyph keys are defined", function()
  local required = { "G_BoxTop", "G_Title", "G_Subtitle", "G_BoxBottom", "G_SepIntegrity",
    "G_SepBuffer", "G_SepRule", "G_BarCog", "G_BarMem", "G_BarStr", "G_BarCom", "G_Prompt" }
  for _, k in ipairs(required) do
    if active[k] == nil then error("missing " .. k, 0) end
  end
end)

-- Glyph composites per mode
for _, mode in ipairs({ "unicode", "ascii" }) do
  local vars = mode_vars(active, alternate, mode)
  local m = MODES[mode]

  test(mode .. ": box, title, and separator lines are exactly " .. COLUMNS .. " columns", function()
    for _, k in ipairs(BOX_KEYS) do
      local text = vars[k]
      check_allowed(text, mode .. " " .. k)
      eq(#codepoints(text), COLUMNS, mode .. " " .. k .. " width")
    end
  end)

  test(mode .. ": telemetry bars have " .. BAR_CELLS .. " cells and match their percentages", function()
    for k, pct in pairs(BAR_EXPECTED) do
      local text = vars[k]
      check_allowed(text, mode .. " " .. k)
      local open, close = text:find("%[")
      local _, close_pos = text:find("%]")
      local inner_start, inner_end = open + 1, close_pos - 1
      local inner = text:sub(inner_start, inner_end)
      local cps = codepoints(inner)
      local fill, empty = 0, 0
      for _, cp in ipairs(cps) do
        if cp == m.fill then fill = fill + 1
        elseif cp == m.empty then empty = empty + 1
        else error(k .. ": unexpected bar cell U+" .. ("%04X"):format(cp), 0) end
      end
      eq(fill + empty, BAR_CELLS, k .. " cell count")
      eq(fill, math.floor(pct * BAR_CELLS / 100 + 0.5), k .. " filled cells for " .. pct .. "%")
      local suffix = text:sub(close_pos + 1)
      eq(suffix, " " .. pct .. "%", k .. " percentage suffix")
    end
  end)

  test(mode .. ": prompt and all glyph lines use only allowed characters", function()
    for k in pairs(vars) do
      if k:match("^G_") then check_allowed(vars[k], mode .. " " .. k) end
    end
    local prompt = vars.G_Prompt
    if #codepoints(prompt) > COLUMNS then error("prompt exceeds " .. COLUMNS .. " columns", 0) end
  end)
end

-- INI structure
test("[Rainmeter] enables SyntaxVersion=2 and includes Variables.inc", function()
  local r = sections["Rainmeter"]
  if not r then error("missing [Rainmeter]", 0) end
  eq(r.SyntaxVersion, "2", "SyntaxVersion")
  eq(r.DynamicWindowSize, "1", "DynamicWindowSize")
  eq(r.BackgroundMode, "2", "BackgroundMode")
  eq(r["@Include"], "#@#Variables.inc", "@Include")
  local f = io.open(VARS_PATH, "rb")
  if not f then error("Variables.inc not found at " .. VARS_PATH, 0) end
  f:close()
end)

test("every meter is a String meter (no graphical meter types)", function()
  local count = 0
  for name, sec in pairs(sections) do
    if sec.Meter ~= nil then
      count = count + 1
      if not ALLOWED_METERS[sec.Meter] then
        error(name .. ": disallowed meter type " .. tostring(sec.Meter), 0)
      end
    end
  end
  if count == 0 then error("no meters found", 0) end
end)

test("every @Inherit reference resolves to an existing section", function()
  for name, sec in pairs(sections) do
    if sec["@Inherit"] then
      for p in sec["@Inherit"]:gmatch("[^|]+") do
        local pname = trim(p)
        if not sections[pname] then error(name .. ": missing [" .. pname .. "]", 0) end
        if sections[pname].Meter ~= nil then
          error(name .. ": inherits from a meter section [" .. pname .. "]", 0)
        end
      end
    end
  end
end)

test("each meter occupies a unique row (no vertical overlap)", function()
  local rows, count = {}, 0
  for name, sec in pairs(sections) do
    if sec.Meter ~= nil then
      local y = sec.Y
      if not y then error(name .. ": missing Y", 0) end
      local row = y:match(ROW_PATTERN)
      if not row then error(name .. ": Y does not use the layout grid: " .. y, 0) end
      row = tonumber(row)
      if rows[row] then error(name .. " and " .. rows[row] .. " share row " .. row, 0) end
      rows[row] = name
      count = count + 1
    end
  end
  if count == 0 then error("no positioned meters", 0) end
end)

-- Per-meter checks in each mode
for _, mode in ipairs({ "unicode", "ascii" }) do
  local vars = mode_vars(active, alternate, mode)

  test(mode .. ": every meter text fits within " .. COLUMNS .. " columns and resolves cleanly", function()
    for name, sec in pairs(sections) do
      if sec.Meter ~= nil then
        local where = mode .. " [" .. name .. "]"
        local text = resolve(sec.Text or "", vars, where)
        if text:match("#[%w_@]+#") then error(where .. ": unresolved variable token in text", 0) end
        if text:match("^%s") or text:match("%s$") then
          error(where .. ": leading or trailing spaces are trimmed by Rainmeter", 0)
        end
        check_allowed(text, where)
        local width = #codepoints(text)
        if width > COLUMNS then error(where .. ": width " .. width .. " exceeds " .. COLUMNS, 0) end
      end
    end
  end)

  test(mode .. ": bracketed tokens in text do not collide with section names", function()
    for name, sec in pairs(sections) do
      if sec.Meter ~= nil then
        local text = resolve(sec.Text or "", vars, name)
        for tok in text:gmatch("%[([%w_]+)%]") do
          if sections[tok] then
            error(mode .. " [" .. name .. "]: token [" .. tok .. "] matches a section name", 0)
          end
        end
      end
    end
  end)

  test(mode .. ": effective colors are valid RRGGBBAA hex", function()
    for name, sec in pairs(sections) do
      if sec.Meter ~= nil then
        local color = effective(sections, name, "FontColor")
        if not color then error(name .. ": no FontColor", 0) end
        color = resolve(color, vars, name)
        if not color:match("^%x%x%x%x%x%x%x%x$") then
          error(name .. ": invalid color " .. color, 0)
        end
      end
    end
  end)

  test(mode .. ": effective font face and X position are defined for every meter", function()
    for name, sec in pairs(sections) do
      if sec.Meter ~= nil then
        local face = effective(sections, name, "FontFace")
        if not face then error(name .. ": no FontFace", 0) end
        if resolve(face, vars, name) ~= "Consolas" then
          error(name .. ": FontFace is not Consolas", 0)
        end
        if not effective(sections, name, "X") then error(name .. ": no X", 0) end
      end
    end
  end)
end

-- Palette contrast (WCAG 2.x relative luminance)
local function srgb_linear(c)
  local v = c / 255
  if v <= 0.03928 then return v / 12.92 end
  return ((v + 0.055) / 1.055) ^ 2.4
end

local function luminance(hex6)
  local r = tonumber(hex6:sub(1, 2), 16)
  local g = tonumber(hex6:sub(3, 4), 16)
  local b = tonumber(hex6:sub(5, 6), 16)
  return 0.2126 * srgb_linear(r) + 0.7152 * srgb_linear(g) + 0.0722 * srgb_linear(b)
end

local function contrast(hexA, hexB)
  local la, lb = luminance(hexA), luminance(hexB)
  if la < lb then la, lb = lb, la end
  return (la + 0.05) / (lb + 0.05)
end

test("text palette meets WCAG AA contrast (4.5:1) against background", function()
  local bg = active.ColBackground:sub(1, 6)
  for _, key in ipairs({ "ColPrimary", "ColSecondary", "ColMuted", "ColSeparator",
    "ColWarning", "ColCritical", "ColPersonal" }) do
    local ratio = contrast(active[key]:sub(1, 6), bg)
    if ratio < 4.5 then
      error(("%s contrast %.2f:1 is below 4.5:1"):format(key, ratio), 0)
    end
  end
end)

-- ---------------------------------------------------------------- report

print(("\n%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
