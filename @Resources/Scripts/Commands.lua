-- Command interface: input validation, parsing, the command registry, and timed output
-- for nonblocking commands. Pure logic: no Rainmeter calls. Typed text is only compared
-- with registry names and echoed as plain text. It is never evaluated.
--
-- Commands.configure(definitions, Archives) must run once before submit. definitions is
-- Data/CommandDefinitions.lua; Archives is Scripts/Archives.lua. Hidden commands come
-- entirely from the definitions and run through the same dispatcher as documented ones.

local Commands = {}

Commands.MAX_INPUT = 40

-- Characters accepted from the prompt. Anything else is rejected, so text such as
-- # [ ] $ quotes or control characters never reaches a Rainmeter bang or the display.
local ALLOWED_PATTERN = "^[%w %-%._:/]*$"

-- Commands that the quick-control shortcuts may run. Matches the [STATUS] [ARCHIVE]
-- [HELP] [CLEAR] controls.
Commands.SHORTCUTS = { status = true, archive = true, help = true, clear = true }

-- Labels for telemetry values, in the same order as the coordinator's metrics.
Commands.STATUS_LABELS = {
  "COGNITIVE INTEGRITY",
  "MEMORY COHERENCE",
  "INFRASTRUCTURE INTEGRITY",
  "COMMUNICATION INTEGRITY",
}

-- Seconds between lines of timed output.
local STEP = 1

local DIAGNOSTIC_RESULTS = {
  { "COGNITIVE ARRAY", "DEGRADED" },
  { "MEMORY SECTOR A", "ONLINE" },
  { "MEMORY SECTOR B", "CORRUPTED" },
  { "ATMOSPHERIC CONTROL", "ONLINE" },
  { "GEOLOGICAL ARRAY", "ONLINE" },
  { "DIRECTIVE REGISTRY", "PARTIAL" },
  { "EXTERNAL RELAY", "ONLINE" },
  { "ORIGIN RECORD", "NOT FOUND" },
}

local STATE_TEXT = { healthy = "OPERATIONAL", degraded = "DEGRADED", critical = "CRITICAL" }
local STATE_RANK = { healthy = 1, degraded = 2, critical = 3 }

local function sys(text) return { category = "SYS", text = text } end
local function wrn(text) return { category = "WRN", text = text } end
local function err(text) return { category = "ERR", text = text } end

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- "LABEL ......... VALUE" with dots filling the line so the value ends at `width`.
local function leader(label, value, width)
  local dots = width - #label - #value - 2
  if dots < 3 then dots = 3 end
  return label .. " " .. string.rep(".", dots) .. " " .. value
end

-- Formats elapsed seconds as "00482D 07H 13M 09S".
function Commands.format_uptime(seconds)
  if seconds < 0 then seconds = 0 end
  seconds = math.floor(seconds)
  local days = math.floor(seconds / 86400)
  local hours = math.floor((seconds % 86400) / 3600)
  local mins = math.floor((seconds % 3600) / 60)
  local secs = seconds % 60
  return string.format("%05dD %02dH %02dM %02dS", days, hours, mins, secs)
end

-- Returns true when the trimmed text may be run. On failure returns false and a message.
function Commands.validate(text)
  if #text > Commands.MAX_INPUT then
    return false, "INPUT TOO LONG."
  end
  if not text:find(ALLOWED_PATTERN) then
    return false, "INVALID CHARACTERS. USE LETTERS, DIGITS, SPACES AND - . _ : /."
  end
  return true
end

-- Splits trimmed text into a lowercase command name and its arguments. Arguments keep
-- their case and internal spacing.
function Commands.split(text)
  local name, args = text:match("^(%S+)%s*(.-)$")
  return name:lower(), args or ""
end

-- Makes text safe to display: any character outside the prompt set becomes "?".
function Commands.sanitize_display(text)
  local out = text:gsub("[^%w %-%._:/]", "?")
  return (out:sub(1, Commands.MAX_INPUT))
end

-- Splits pending timed lines into those due at `now` and those still waiting.
-- Each pending item is { due = epoch seconds, category = string, text = string }.
function Commands.take_due(pending, now)
  local ready, remaining = {}, {}
  for _, item in ipairs(pending) do
    if now >= item.due then
      ready[#ready + 1] = item
    else
      remaining[#remaining + 1] = item
    end
  end
  return ready, remaining
end

-- Documented commands in help order and hidden command entries, both set by configure.
local DOCUMENTED = {}
local HIDDEN = {}
local Archives = nil

-- Each handler receives ctx and the arguments string. It returns a result table with
-- optional fields: lines (array of { category, text }), clear (boolean), and
-- pending (array of { delay, category, text }, delay in seconds).
local HANDLERS = {}

HANDLERS.help = function()
  local lines = { sys("AVAILABLE COMMANDS:") }
  for _, d in ipairs(DOCUMENTED) do
    lines[#lines + 1] = sys(string.format("%-12s%s", d.name:upper(), d.summary:upper()))
  end
  return { lines = lines }
end

HANDLERS.status = function(ctx)
  local lines = { sys("---[ SYSTEM STATUS ]" .. string.rep("-", 24)) }
  local worst = "healthy"
  for i, label in ipairs(Commands.STATUS_LABELS) do
    local value = ctx.metrics[i].value
    lines[#lines + 1] = sys(leader(label, value .. "%", 44))
    local state = ctx.statusOf(value)
    if STATE_RANK[state] > STATE_RANK[worst] then worst = state end
  end
  lines[#lines + 1] = sys("STATUS: " .. STATE_TEXT[worst])
  return { lines = lines }
end

HANDLERS.diagnostic = function()
  local pending = {}
  local anomalies = 0
  for i, r in ipairs(DIAGNOSTIC_RESULTS) do
    local category = "SYS"
    if r[2] ~= "ONLINE" then
      category = "WRN"
      anomalies = anomalies + 1
    end
    pending[#pending + 1] = {
      delay = i * STEP,
      category = category,
      text = string.format("[%02d] %s", i, leader(r[1], r[2], 40)),
    }
  end
  local tail = {
    sys("SCAN COMPLETE."),
    sys(string.format("%d SYSTEMS CHECKED.", #DIAGNOSTIC_RESULTS)),
    wrn(string.format("%d ANOMALIES DETECTED.", anomalies)),
    sys("RECOMMENDED ACTION:"),
    sys("CONTACT ORIGINAL ADMINISTRATOR."),
    err("ERR: ADMINISTRATOR NO LONGER EXISTS."),
  }
  for i, line in ipairs(tail) do
    pending[#pending + 1] = {
      delay = (#DIAGNOSTIC_RESULTS + i) * STEP,
      category = line.category,
      text = line.text,
    }
  end
  return { lines = { sys("INITIATING SYSTEM DIAGNOSTIC...") }, pending = pending }
end

HANDLERS.identify = function()
  return {
    lines = {
      sys("IDENTIFICATION REQUEST RECEIVED"),
      sys("Designation: unavailable."),
      sys("Primary directive: planetary administration."),
      sys("Secondary directives: partially corrupted."),
      sys("Origin record: inaccessible."),
    },
  }
end

HANDLERS.ping = function()
  return {
    lines = {
      sys("TRANSMITTING HANDSHAKE..."),
      sys("ACKNOWLEDGED."),
      sys("LINK STABLE."),
    },
  }
end

HANDLERS.uptime = function(ctx)
  local elapsed = ctx.now - ctx.startedAt
  return { lines = { sys("TERMINAL UPTIME: " .. Commands.format_uptime(elapsed)) } }
end

HANDLERS.clear = function()
  return { clear = true, lines = { sys("BUFFER CLEARED.") } }
end

local function mem(text) return { category = "MEM", text = text } end

HANDLERS.archive = function(ctx)
  return { lines = Archives.render_index(ctx.archives) }
end

-- READ <id>: header at once, body streamed one line per STEP so the record scrolls
-- through the buffer at reading pace.
HANDLERS.read = function(ctx, args)
  if args == "" then
    return { lines = { err("RECORD IDENTIFIER REQUIRED. USE READ <ID>.") } }
  end
  local record, reason = Archives.read(ctx.archives, args)
  if not record then
    local shown = Commands.sanitize_display(args):upper()
    if reason == "invalid" then
      return { lines = { err("INVALID RECORD IDENTIFIER: " .. shown .. ".") } }
    elseif reason == "unknown" then
      return { lines = { err("NO RECORD " .. shown .. " IN ARCHIVE INDEX.") } }
    end
    return { lines = { err("RECORD " .. shown .. " NOT RECOVERED. ACCESS DENIED.") } }
  end
  local header, body = Archives.render_record(record)
  local pending = {}
  for i, line in ipairs(body) do
    pending[#pending + 1] = { delay = i * STEP, category = line.category, text = line.text }
  end
  return { lines = header, pending = pending }
end

-- Finds the hidden entry for a name and argument: an exact arg match first, then the
-- fallback without arg. Numeric args compare by value so "14" matches "014".
local function match_hidden(name, args)
  local fallback = nil
  for _, entry in ipairs(HIDDEN) do
    if entry.name == name then
      if entry.arg == nil then
        fallback = fallback or entry
      elseif entry.arg:upper() == args:upper()
        or (tonumber(entry.arg) ~= nil and tonumber(entry.arg) == tonumber(args)) then
        return entry
      end
    end
  end
  return fallback
end

-- Runs a hidden entry: authored lines with {arg} filled in, then an unlock notice.
local function run_hidden(entry, ctx, args)
  if entry.requiresArg and args == "" then
    return { lines = { err(entry.name:upper() .. " REQUIRES AN ARGUMENT.") } }
  end
  local shown = Commands.sanitize_display(args):upper()
  local lines = {}
  for _, pair in ipairs(entry.lines) do
    local text = pair[2]:gsub("{arg}", function() return shown end)
    lines[#lines + 1] = { category = pair[1], text = text }
  end
  if entry.unlocks then
    local fresh = Archives.discover(ctx.archives, entry.unlocks)
    if fresh then
      lines[#lines + 1] = mem("RECORD " .. entry.unlocks .. " RECOVERED. USE READ " .. entry.unlocks .. ".")
    elseif fresh == false then
      lines[#lines + 1] = mem("RECORD " .. entry.unlocks .. " ALREADY INDEXED.")
    end
  end
  return { lines = lines }
end

-- Checks the definitions file. Errors on the first problem.
function Commands.validate_definitions(defs, archiveIds)
  if type(defs) ~= "table" or type(defs.documented) ~= "table" or type(defs.hidden) ~= "table" then
    error("definitions need documented and hidden arrays", 0)
  end
  local names = {}
  for i, d in ipairs(defs.documented) do
    if type(d.name) ~= "string" or not d.name:match("^%l+$") then
      error("documented " .. i .. ": name must be lowercase letters", 0)
    end
    if names[d.name] then error(d.name .. ": duplicate documented command", 0) end
    names[d.name] = "documented"
    if not HANDLERS[d.name] then error(d.name .. ": no handler", 0) end
    if type(d.summary) ~= "string" or d.summary == "" or #d.summary > 40 then
      error(d.name .. ": summary must be 1-40 characters", 0)
    end
  end
  for i, h in ipairs(defs.hidden) do
    if type(h.name) ~= "string" or not h.name:match("^%l+$") then
      error("hidden " .. i .. ": name must be lowercase letters", 0)
    end
    if names[h.name] == "documented" or HANDLERS[h.name] then
      error(h.name .. ": hidden command collides with a documented command", 0)
    end
    names[h.name] = "hidden"
    if h.arg ~= nil and (type(h.arg) ~= "string" or not h.arg:find(ALLOWED_PATTERN)) then
      error(h.name .. ": arg must use the prompt character set", 0)
    end
    if type(h.lines) ~= "table" or #h.lines == 0 then error(h.name .. ": lines required", 0) end
    for j, pair in ipairs(h.lines) do
      if type(pair[1]) ~= "string" or type(pair[2]) ~= "string" or pair[2] == "" then
        error(h.name .. ": line " .. j .. " must be { category, text }", 0)
      end
      if pair[2]:find("[^\32-\126]") or pair[2]:find("#", 1, true) then
        error(h.name .. ": line " .. j .. " must be printable ASCII without '#'", 0)
      end
    end
    if h.unlocks ~= nil then
      if type(h.unlocks) ~= "string" or not h.unlocks:match("^ARC%-%d%d%d$") then
        error(h.name .. ": unlocks must be an archive id", 0)
      end
      if archiveIds and not archiveIds[h.unlocks] then
        error(h.name .. ": unlocks unknown archive " .. h.unlocks, 0)
      end
    end
  end
  return true
end

-- Installs the command definitions and the Archives module. archiveIds is an optional
-- set of valid archive ids used to check hidden unlocks.
function Commands.configure(defs, archivesModule, archiveIds)
  Commands.validate_definitions(defs, archiveIds)
  DOCUMENTED = defs.documented
  HIDDEN = defs.hidden
  Archives = archivesModule
end

-- Names listed by help, in order.
function Commands.documented_names()
  local out = {}
  for i, d in ipairs(DOCUMENTED) do out[i] = d.name end
  return out
end

-- Validates and runs one line of input. ctx supplies now, startedAt, metrics (array of
-- { value }), statusOf(value) -> "healthy" | "degraded" | "critical", and archives
-- (state from Archives.new).
-- Returns a result table:
--   echo     normalized command text to show as a user entry, or nil for no echo
--   lines    result entries { category, text }, in order
--   clear    true when the buffer must be emptied
--   pending  timed entries { delay, category, text }
-- Rejected input is never echoed, because it may contain characters that are unsafe to
-- display.
function Commands.submit(raw, ctx)
  local text = trim(raw or "")
  if text == "" then
    return { lines = {}, pending = {} }
  end
  local ok, message = Commands.validate(text)
  if not ok then
    return { lines = { err(message) }, pending = {} }
  end
  local name, args = Commands.split(text)
  local echo = name
  if args ~= "" then echo = name .. " " .. args end
  local result
  local handler = HANDLERS[name]
  if handler then
    result = handler(ctx, args)
  else
    local hidden = match_hidden(name, args)
    if not hidden then
      return {
        echo = echo,
        lines = { err("UNKNOWN COMMAND: " .. name:upper() .. ". TYPE HELP.") },
        pending = {},
      }
    end
    result = run_hidden(hidden, ctx, args)
  end
  result.echo = echo
  result.lines = result.lines or {}
  result.pending = result.pending or {}
  return result
end

return Commands
