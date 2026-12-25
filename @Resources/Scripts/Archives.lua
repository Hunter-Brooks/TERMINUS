-- Archive records: validation, discovery state, lookup, and record rendering.
-- Pure logic: no Rainmeter calls. Content lives in Data/Archives.lua.

local Archives = {}

Archives.CLASSES = { PUBLIC = true, PARTIAL = true, RESTRICTED = true, UNKNOWN = true }

-- Records with integrity below this show a compromised warning after the body.
Archives.COMPROMISED_BELOW = 60

-- Width of the text column in the transmission buffer: 60 columns less the
-- "HH:MM:SS [MEM] " prefix. Rules are drawn to this width; body text is wrapped on display.
Archives.TEXT_WIDTH = 45

local ID_PATTERN = "^ARC%-%d%d%d$"

local function printable(s)
  return type(s) == "string" and s ~= "" and not s:find("[^\32-\126]") and not s:find("#", 1, true)
end

-- Checks authored records. Errors on the first invalid entry.
function Archives.validate(records)
  local seen = {}
  for i, r in ipairs(records) do
    local label = tostring(r.id or ("#" .. i))
    if type(r.id) ~= "string" or not r.id:match(ID_PATTERN) then
      error("archive " .. i .. ": id must look like ARC-001", 0)
    end
    if seen[r.id] then error(label .. ": duplicate id", 0) end
    seen[r.id] = true
    if not printable(r.title) or #r.title > 25 then
      error(label .. ": title must be printable ASCII, 1-25 characters, no '#'", 0)
    end
    if not Archives.CLASSES[r.class] then error(label .. ": unknown class", 0) end
    if not printable(r.origin) or #r.origin > 30 then
      error(label .. ": origin must be printable ASCII, 1-30 characters, no '#'", 0)
    end
    if type(r.integrity) ~= "number" or r.integrity < 0 or r.integrity > 100
      or r.integrity ~= math.floor(r.integrity) then
      error(label .. ": integrity must be an integer 0-100", 0)
    end
    if type(r.discovered) ~= "boolean" then error(label .. ": discovered must be true or false", 0) end
    if type(r.body) ~= "table" or #r.body == 0 then error(label .. ": body must be a non-empty array", 0) end
    for j, para in ipairs(r.body) do
      if not printable(para) then
        error(label .. ": body paragraph " .. j .. " must be printable ASCII without '#'", 0)
      end
      if #para > 200 then error(label .. ": body paragraph " .. j .. " longer than 200 characters", 0) end
    end
  end
  return true
end

-- Builds archive state from the authored records.
function Archives.new(records)
  Archives.validate(records)
  local state = { records = records, byId = {}, discovered = {} }
  for _, r in ipairs(records) do
    state.byId[r.id] = r
    if r.discovered then state.discovered[r.id] = true end
  end
  return state
end

-- Normalizes user input to a record id. Accepts "ARC-004", "arc-004", "arc 004", "004"
-- or "4". Returns nil when the text is not an identifier.
function Archives.normalize_id(text)
  local digits = text:upper():match("^%s*ARC[%-%s]?(%d+)%s*$") or text:match("^%s*(%d+)%s*$")
  if not digits then return nil end
  local n = tonumber(digits)
  if n == nil or n > 999 then return nil end
  return string.format("ARC-%03d", n)
end

function Archives.exists(state, id)
  return state.byId[id] ~= nil
end

function Archives.is_discovered(state, id)
  return state.discovered[id] == true
end

-- Marks a record discovered. Returns true if it was not discovered before, false if it
-- already was, and nil when the id is unknown.
function Archives.discover(state, id)
  if not state.byId[id] then return nil end
  if state.discovered[id] then return false end
  state.discovered[id] = true
  return true
end

-- Discovered records in id order.
function Archives.list(state)
  local out = {}
  for _, r in ipairs(state.records) do
    if state.discovered[r.id] then out[#out + 1] = r end
  end
  return out
end

-- Returns a discovered record, or nil and a reason: "invalid", "unknown" or "locked".
function Archives.read(state, text)
  local id = Archives.normalize_id(text or "")
  if not id then return nil, "invalid" end
  local r = state.byId[id]
  if not r then return nil, "unknown" end
  if not state.discovered[id] then return nil, "locked" end
  return r
end

-- "---[ LABEL ]-----" filled to `width` columns.
local function rule(label, width)
  local head = "---[ " .. label .. " ]"
  return head .. string.rep("-", math.max(0, width - #head))
end

-- "+== TITLE ====+" filled to `width` columns.
local function box(label, width)
  local head = "+== " .. label .. " "
  return head .. string.rep("=", math.max(0, width - #head - 1)) .. "+"
end

-- Formats the archive index as { category, text } lines.
function Archives.render_index(state, width)
  width = width or Archives.TEXT_WIDTH
  local lines = { { category = "MEM", text = rule("RECOVERED ARCHIVES", width) } }
  local records = Archives.list(state)
  if #records == 0 then
    lines[#lines + 1] = { category = "MEM", text = "NO RECORDS RECOVERED." }
    return lines
  end
  lines[#lines + 1] = { category = "MEM", text = string.format("%-8s %-10s %s", "ID", "CLASS", "TITLE") }
  for _, r in ipairs(records) do
    lines[#lines + 1] = { category = "MEM", text = string.format("%-8s %-10s %s", r.id, r.class, r.title) }
  end
  lines[#lines + 1] = { category = "MEM", text = "Use READ <ID> to retrieve a record." }
  return lines
end

-- Formats one record as a terminal document. Returns two arrays of { category, text }:
-- the header to show at once, and the body lines to stream one at a time.
function Archives.render_record(r, width)
  width = width or Archives.TEXT_WIDTH
  local header = {
    { category = "MEM", text = box("ARCHIVE RECORD: " .. r.id, width) },
    { category = "MEM", text = "CLASSIFICATION: " .. r.class },
    { category = "MEM", text = "ORIGIN: " .. r.origin },
    { category = "MEM", text = string.format("INTEGRITY: %d%%", r.integrity) },
    { category = "MEM", text = rule("BEGIN RECORD", width) },
  }
  local body = {}
  for _, para in ipairs(r.body) do
    body[#body + 1] = { category = "MEM", text = para }
  end
  body[#body + 1] = { category = "MEM", text = rule("END RECORD", width) }
  if r.integrity < Archives.COMPROMISED_BELOW then
    body[#body + 1] = { category = "WRN", text = "WARNING: Record integrity compromised." }
  end
  return header, body
end

return Archives
