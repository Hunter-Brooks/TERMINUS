-- TERMINUS logic tests (Phases 2-4). Standalone Lua 5.1. No Rainmeter required.
-- Run from the TERMINUS folder:  lua Tests\test_logic.lua
-- Exit code 0 = all checks passed, 1 = at least one check failed.
-- Randomness uses seeded generators so every run is repeatable.

local ROOT = (arg and arg[0] or ""):match("^(.*)[/\\]Tests[/\\][^/\\]*$") or "."
local SCRIPTS = ROOT .. "/@Resources/Scripts/"
local DATA = ROOT .. "/@Resources/Data/"

local Presentation = dofile(SCRIPTS .. "Presentation.lua")
local Telemetry = dofile(SCRIPTS .. "Telemetry.lua")
local Transmissions = dofile(SCRIPTS .. "Transmissions.lua")
local Commands = dofile(SCRIPTS .. "Commands.lua")
local Archives = dofile(SCRIPTS .. "Archives.lua")
local messages = dofile(DATA .. "Messages.lua")
local archiveRecords = dofile(DATA .. "Archives.lua")
local definitions = dofile(DATA .. "CommandDefinitions.lua")

local function archive_ids()
  local ids = {}
  for _, r in ipairs(archiveRecords) do ids[r.id] = true end
  return ids
end
Commands.configure(definitions, Archives, archive_ids())

local ASCII = Presentation.BAR_STYLES.ascii
local UNICODE = Presentation.BAR_STYLES.unicode

-- ---------------------------------------------------------------- helpers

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

local function is_true(value, msg)
  if not value then error(msg or "expected true", 0) end
end

-- Park-Miller generator returning integers in [low, high].
local function lcg(seed)
  local s = seed
  return function(low, high)
    s = (s * 16807) % 2147483647
    return low + (s % (high - low + 1))
  end
end

-- Returns the given integers in order; fails if a value is out of the requested range.
local function sequence(values)
  local i = 0
  return function(low, high)
    i = i + 1
    local v = values[i]
    assert(v ~= nil, "rng sequence exhausted")
    assert(v >= low and v <= high, "rng value " .. v .. " outside " .. low .. ".." .. high)
    return v
  end
end

local function count_chars(s, ch)
  local _, n = s:gsub(ch, "")
  return n
end

-- ---------------------------------------------------------------- Presentation

test("bar: 62% at 20 cells uses 12 filled and 8 empty (matches Phase 1 layout)", function()
  eq(Presentation.bar(62, 20, ASCII), string.rep("=", 12) .. string.rep(".", 8))
end)

test("bar: Phase 1 percentages 24, 79 and 91 round to 5, 16 and 18 filled cells", function()
  eq(count_chars(Presentation.bar(24, 20, ASCII), "="), 5, "24%")
  eq(count_chars(Presentation.bar(79, 20, ASCII), "="), 16, "79%")
  eq(count_chars(Presentation.bar(91, 20, ASCII), "="), 18, "91%")
end)

test("bar: 0 and 100 are fully empty and fully filled", function()
  eq(Presentation.bar(0, 20, ASCII), string.rep(".", 20))
  eq(Presentation.bar(100, 20, ASCII), string.rep("=", 20))
end)

test("bar: out-of-range percentages are clamped", function()
  eq(Presentation.bar(-5, 20, ASCII), string.rep(".", 20), "below 0")
  eq(Presentation.bar(150, 20, ASCII), string.rep("=", 20), "above 100")
end)

test("bar: cell count is constant for every percentage 0..100", function()
  for pct = 0, 100 do
    local b = Presentation.bar(pct, 20, ASCII)
    eq(#b, 20, "length at " .. pct .. "%")
  end
end)

test("bar: unicode style uses full block and light shade", function()
  local expected = string.rep(UNICODE.fill, 10) .. string.rep(UNICODE.empty, 10)
  eq(Presentation.bar(50, 20, UNICODE), expected)
  eq(UNICODE.fill, "\226\150\136", "U+2588 bytes")
  eq(UNICODE.empty, "\226\150\145", "U+2591 bytes")
end)

test("telemetry_line: reproduces the Phase 1 COGNITION and MEMORY rows exactly", function()
  eq(Presentation.telemetry_line("COGNITION", 62, 20, ASCII, 13),
    "COGNITION    [============........] 62%")
  eq(Presentation.telemetry_line("MEMORY", 24, 20, ASCII, 13),
    "MEMORY       [=====...............] 24%")
end)

test("telemetry_line: every label and value fits within 60 columns", function()
  for _, label in ipairs({ "COGNITION", "MEMORY", "STRUCTURE", "COMMS" }) do
    local line = Presentation.telemetry_line(label, 100, 20, ASCII, 13)
    is_true(#line <= Presentation.COLUMNS, label .. " width " .. #line)
  end
end)

test("wrap: short text stays on one line", function()
  local lines = Presentation.wrap("short text", 45)
  eq(#lines, 1)
  eq(lines[1], "short text")
end)

test("wrap: empty text returns one empty line", function()
  local lines = Presentation.wrap("", 45)
  eq(#lines, 1)
  eq(lines[1], "")
end)

test("wrap: text that fits keeps its internal spacing for aligned columns", function()
  local text = "ARC-001  PUBLIC     Administration Protocols"
  local lines = Presentation.wrap(text, 45)
  eq(#lines, 1)
  eq(lines[1], text)
end)

test("wrap: lines respect the width and no words are lost", function()
  local text = "I remember this place. I cannot remember why."
  local lines = Presentation.wrap(text, 20)
  for _, line in ipairs(lines) do
    is_true(#line <= 20, "line too long: " .. line)
  end
  eq(table.concat(lines, " "), text, "rejoined text")
end)

test("wrap: words longer than the width are hard-split", function()
  local lines = Presentation.wrap(string.rep("x", 70), 45)
  eq(#lines, 2)
  eq(#lines[1], 45)
  eq(#lines[2], 25)
end)

test("entry_lines: single-line entry has timestamp, category, and category colour", function()
  local rows = Presentation.entry_lines({ stamp = "17:02:11", category = "SYS", text = "Atmospheric relay synchronized." })
  eq(#rows, 1)
  eq(rows[1].text, "17:02:11 [SYS] Atmospheric relay synchronized.")
  eq(rows[1].colorVar, "ColSecondary")
end)

test("entry_lines: wrapped entry indents continuation rows and stays within 60 columns", function()
  local rows = Presentation.entry_lines({
    stamp = "17:09:41", category = "???",
    text = "I remember this place. I cannot remember why, and the archive keeps the rest.",
  })
  is_true(#rows >= 2, "expected wrapping")
  eq(rows[1].colorVar, "ColPersonal")
  eq(rows[1].text:sub(1, 15), "17:09:41 [???] ")
  for i = 2, #rows do
    eq(rows[i].text:sub(1, 15), string.rep(" ", 15), "indent on row " .. i)
  end
  for _, row in ipairs(rows) do
    is_true(#row.text <= Presentation.COLUMNS, "row too wide: " .. row.text)
  end
end)

test("entry_lines: category colours map as specified", function()
  local map = { WRN = "ColWarning", ERR = "ColCritical", ["???"] = "ColPersonal", USR = "ColPrimary", MNT = "ColSecondary" }
  for cat, var in pairs(map) do
    local rows = Presentation.entry_lines({ stamp = "00:00:00", category = cat, text = "x" })
    eq(rows[1].colorVar, var, cat)
  end
end)

local function entry(i)
  return { stamp = string.format("00:00:%02d", i), category = "SYS", text = "msg " .. i }
end

test("visible_rows: returns exactly the requested rows, blank at top when history is short", function()
  local rows = Presentation.visible_rows({}, 9)
  eq(#rows, 9)
  for _, row in ipairs(rows) do eq(row.text, "") end
end)

test("visible_rows: newest entry is the bottom row", function()
  local history = { entry(1), entry(2) }
  local rows = Presentation.visible_rows(history, 9)
  eq(#rows, 9)
  eq(rows[9].text, "00:00:02 [SYS] msg 2")
  eq(rows[8].text, "00:00:01 [SYS] msg 1")
  eq(rows[7].text, "")
end)

test("visible_rows: keeps only the newest rows when history is longer than the pool", function()
  local history = {}
  for i = 1, 20 do history[i] = entry(i) end
  local rows = Presentation.visible_rows(history, 9)
  eq(#rows, 9)
  eq(rows[1].text, "00:00:12 [SYS] msg 12")
  eq(rows[9].text, "00:00:20 [SYS] msg 20")
end)

-- ---------------------------------------------------------------- Telemetry

local function telemetry_config(overrides)
  local c = {
    metrics = { { id = "a", initial = 62 }, { id = "b", initial = 24 } },
    min = 10, max = 98, maxStep = 2, interval = 15, healthy = 60, degraded = 30,
  }
  for k, v in pairs(overrides or {}) do c[k] = v end
  return c
end

test("telemetry: initial values are stored and clamped to bounds", function()
  local state = Telemetry.new(telemetry_config({
    metrics = { { id = "low", initial = 5 }, { id = "high", initial = 150 } },
  }), lcg(1), 0)
  eq(state.metrics[1].value, 10, "low clamp")
  eq(state.metrics[2].value, 98, "high clamp")
end)

test("telemetry: 5000 steps keep values within bounds and each change within maxStep", function()
  local state = Telemetry.new(telemetry_config(), lcg(42), 0)
  local c = state.config
  for _ = 1, 5000 do
    local before = {}
    for i, m in ipairs(state.metrics) do before[i] = m.value end
    Telemetry.step(state)
    for i, m in ipairs(state.metrics) do
      is_true(m.value >= c.min and m.value <= c.max, "out of bounds: " .. m.value)
      is_true(math.abs(m.value - before[i]) <= c.maxStep, "step too large")
    end
  end
end)

test("telemetry: tick waits for the interval, then steps and reschedules", function()
  local state = Telemetry.new(telemetry_config(), sequence({ 1, 1 }), 1000)
  eq(state.nextAt, 1015, "first due time")
  local v = state.metrics[1].value
  eq(Telemetry.tick(state, 1014), false, "before due")
  eq(state.metrics[1].value, v, "value unchanged before due")
  eq(Telemetry.tick(state, 1015), true, "at due")
  eq(state.nextAt, 1030, "rescheduled")
end)

test("telemetry: a backward clock jump pulls the schedule back instead of freezing", function()
  local state = Telemetry.new(telemetry_config(), lcg(7), 1000)
  eq(Telemetry.tick(state, 500), false, "backward jump does not step early")
  eq(state.nextAt, 515, "rescheduled to one interval from now")
  eq(Telemetry.tick(state, 515), true, "steps when the new schedule is due")
end)

test("telemetry: status thresholds map healthy, degraded and critical", function()
  local c = telemetry_config()
  eq(Telemetry.status(62, c), "healthy")
  eq(Telemetry.status(60, c), "healthy", "healthy boundary")
  eq(Telemetry.status(59, c), "degraded", "degraded upper")
  eq(Telemetry.status(30, c), "degraded", "degraded boundary")
  eq(Telemetry.status(29, c), "critical", "critical boundary")
  eq(Telemetry.status(24, c), "critical")
end)

test("telemetry: status colours use palette variable names", function()
  eq(Telemetry.STATUS_COLOR.healthy, "ColPrimary")
  eq(Telemetry.STATUS_COLOR.degraded, "ColWarning")
  eq(Telemetry.STATUS_COLOR.critical, "ColCritical")
end)

-- ---------------------------------------------------------------- Transmissions

local function tx_config(overrides)
  local c = {
    minInterval = 30, maxInterval = 120, personalChance = 0.03,
    maxHistory = 100, recentExclude = 5,
    formatTime = function(t) return "T" .. t end,
  }
  for k, v in pairs(overrides or {}) do c[k] = v end
  return c
end

local function msg(id, category, weight, extra)
  local m = { id = id, text = "text " .. id, category = category, weight = weight }
  for k, v in pairs(extra or {}) do m[k] = v end
  return m
end

local function rejects(defs)
  local ok = pcall(Transmissions.validate, defs)
  return not ok
end

test("validate: shipped Messages.lua is valid and includes a personal pool", function()
  Transmissions.validate(messages)
  local personal = 0
  for _, m in ipairs(messages) do
    if m.category == "???" then personal = personal + 1 end
  end
  is_true(personal >= 1, "no personal messages")
end)

test("validate: rejects duplicate ids, bad text, bad categories, and bad weights", function()
  is_true(rejects({ msg("x", "SYS", 1), msg("x", "SYS", 1) }), "duplicate id")
  is_true(rejects({ msg("x", "SYS", 1, { text = "" }) }), "empty text")
  is_true(rejects({ msg("x", "SYS", 1, { text = "a#b" }) }), "hash")
  is_true(rejects({ msg("x", "SYS", 1, { text = "caf\195\169" }) }), "non-ASCII")
  is_true(rejects({ msg("x", "SYS", 1, { text = string.rep("a", 201) }) }), "too long")
  is_true(rejects({ msg("x", "BAD", 1) }), "unknown category")
  is_true(rejects({ msg("x", "SYS", 0) }), "zero weight")
  is_true(rejects({ msg("x", "SYS", 1.5) }), "fractional weight")
  is_true(rejects({ msg("x", "SYS", 1, { cooldown = -1 }) }), "negative cooldown")
  is_true(rejects({ { id = "", text = "t", category = "SYS", weight = 1 } }), "empty id")
end)

test("new: first transmission is scheduled from the random interval", function()
  local state = Transmissions.new(tx_config(), { msg("a", "SYS", 1) }, sequence({ 45 }), 1000)
  eq(state.nextAt, 1045)
end)

test("tick: no transmission before due, and one recorded when due", function()
  local state = Transmissions.new(tx_config(), { msg("a", "SYS", 1) }, lcg(1), 1000)
  local due = state.nextAt
  is_true(due >= 1030 and due <= 1120, "first due time " .. due)
  eq(Transmissions.tick(state, due - 1), nil, "before due")
  eq(#state.history, 0)
  local entry_ = Transmissions.tick(state, due)
  is_true(entry_ ~= nil, "due")
  eq(entry_.stamp, "T" .. due)
  eq(entry_.category, "SYS")
  eq(entry_.text, "text a")
  local gap = state.nextAt - due
  is_true(gap >= 30 and gap <= 120, "next gap " .. gap)
end)

test("tick: a backward clock jump pulls the schedule back to one maximum interval", function()
  local state = Transmissions.new(tx_config(), { msg("a", "SYS", 1) }, sequence({ 60 }), 1000)
  state.nextAt = 5000
  eq(Transmissions.tick(state, 1000), nil)
  eq(state.nextAt, 1120, "clamped to now + maxInterval")
end)

test("tick: over an hour, gaps between transmissions stay within 30-120 seconds", function()
  local state = Transmissions.new(tx_config(), { msg("a", "SYS", 1) }, lcg(11), 0)
  local times = {}
  for t = 0, 3600 do
    local e = Transmissions.tick(state, t)
    if e then times[#times + 1] = t end
  end
  is_true(#times >= 20, "expected many transmissions, got " .. #times)
  for i = 2, #times do
    local gap = times[i] - times[i - 1]
    is_true(gap >= 30 and gap <= 120, "gap " .. gap .. " outside 30-120")
  end
end)

test("choose: weighted selection favours the heavier message (about 3:1)", function()
  local a, b = msg("a", "SYS", 3), msg("b", "SYS", 1)
  local state = Transmissions.new(tx_config({ recentExclude = 0 }), { a, b }, lcg(3), 0)
  local countA = 0
  local n = 20000
  for _ = 1, n do
    if Transmissions.choose(state, 0).id == "a" then countA = countA + 1 end
  end
  local share = countA / n
  is_true(share > 0.72 and share < 0.78, "share of a was " .. share)
end)

test("choose: personal pool is picked about 3% of the time (within 2-5%)", function()
  local ordinary, personal = msg("o", "SYS", 1), msg("p", "???", 1)
  local state = Transmissions.new(tx_config({ recentExclude = 0 }), { ordinary, personal }, lcg(5), 0)
  local hits = 0
  local n = 20000
  for _ = 1, n do
    if Transmissions.choose(state, 0).category == "???" then hits = hits + 1 end
  end
  local rate = hits / n
  is_true(rate >= 0.02 and rate <= 0.05, "personal rate was " .. rate)
end)

test("choose: a message on cooldown is not chosen until the cooldown ends", function()
  local x = msg("x", "SYS", 1, { cooldown = 100 })
  local state = Transmissions.new(tx_config({ recentExclude = 0 }), { x }, lcg(9), 0)
  Transmissions.record(state, x, 0)
  eq(Transmissions.choose(state, 50), nil, "during cooldown")
  eq(Transmissions.choose(state, 100).id, "x", "after cooldown")
end)

test("choose: a oneTime message is emitted only once", function()
  local p = msg("p", "???", 1, { oneTime = true })
  local state = Transmissions.new(tx_config(), { p }, lcg(9), 0)
  eq(Transmissions.choose(state, 0).id, "p", "first use")
  Transmissions.record(state, p, 0)
  eq(Transmissions.choose(state, 10000), nil, "second use")
end)

test("choose: recently used messages are excluded", function()
  local a, b = msg("a", "SYS", 1), msg("b", "SYS", 1)
  local state = Transmissions.new(tx_config({ recentExclude = 1 }), { a, b }, lcg(13), 0)
  Transmissions.record(state, a, 0)
  for _ = 1, 50 do
    eq(Transmissions.choose(state, 0).id, "b", "recent a should be excluded")
  end
end)

test("choose: recent exclusion is relaxed when it is the only option", function()
  local a = msg("a", "SYS", 1)
  local state = Transmissions.new(tx_config({ recentExclude = 5 }), { a }, lcg(13), 0)
  Transmissions.record(state, a, 0)
  eq(Transmissions.choose(state, 0).id, "a")
end)

test("record: history is bounded to maxHistory, newest last, version increments", function()
  local a = msg("a", "SYS", 1)
  local state = Transmissions.new(tx_config({ maxHistory = 3, recentExclude = 0 }), { a }, lcg(1), 0)
  for t = 1, 10 do Transmissions.record(state, a, t) end
  eq(#state.history, 3, "bounded length")
  eq(state.history[3].stamp, "T10", "newest last")
  eq(state.history[1].stamp, "T8", "oldest kept")
  eq(state.version, 10, "version")
end)

test("entries keep their full text in history (wrapping is display-only)", function()
  local long = msg("long", "SYS", 1, { text = string.rep("word ", 30) })
  local state = Transmissions.new(tx_config({ recentExclude = 0 }), { long }, lcg(1), 0)
  Transmissions.record(state, long, 0)
  eq(state.history[1].text, long.text)
end)

test("append: adds a plain entry without changing selection or cooldown state", function()
  local a = msg("a", "SYS", 1)
  local state = Transmissions.new(tx_config({ recentExclude = 5 }), { a }, lcg(1), 0)
  Transmissions.record(state, a, 0)
  local recentBefore = #state.recent
  Transmissions.append(state, "USR", "TERM://> status", 60)
  eq(#state.history, 2, "history length")
  eq(state.history[2].text, "TERM://> status", "text")
  eq(state.history[2].category, "USR", "category")
  eq(state.history[2].id, nil, "plain entries carry no message id")
  eq(#state.recent, recentBefore, "recent unchanged")
  eq(state.lastUsed.a, 0, "cooldown clock unchanged")
  eq(state.version, 2, "version")
end)

test("append: history stays bounded to maxHistory", function()
  local a = msg("a", "SYS", 1)
  local state = Transmissions.new(tx_config({ maxHistory = 2, recentExclude = 0 }), { a }, lcg(1), 0)
  for i = 1, 5 do Transmissions.append(state, "SYS", "line " .. i, i) end
  eq(#state.history, 2, "bounded length")
  eq(state.history[2].text, "line 5", "newest kept")
end)

test("clear_history: empties the buffer and keeps selection and one-time state", function()
  local p = msg("p", "???", 1, { oneTime = true })
  local state = Transmissions.new(tx_config({ recentExclude = 0 }), { p }, lcg(1), 0)
  Transmissions.record(state, p, 5)
  Transmissions.clear_history(state)
  eq(#state.history, 0, "history emptied")
  eq(state.usedOnce.p, true, "one-time flag kept")
  eq(state.lastUsed.p, 5, "cooldown clock kept")
  eq(state.version, 2, "version")
end)

-- ---------------------------------------------------------------- Commands

-- Context for command tests. values are the four telemetry percentages in display order.
-- Each context gets a fresh archive state so discovery in one test cannot leak.
local function ctx_for(values, now, startedAt)
  local metrics = {}
  for i, v in ipairs(values) do metrics[i] = { value = v } end
  return {
    now = now or 1000,
    startedAt = startedAt or 0,
    metrics = metrics,
    archives = Archives.new(archiveRecords),
    statusOf = function(v)
      if v >= 60 then return "healthy" end
      if v >= 30 then return "degraded" end
      return "critical"
    end,
  }
end

local function texts(lines)
  local out = {}
  for i, l in ipairs(lines) do out[i] = l.text end
  return table.concat(out, "\n")
end

local HEALTHY = { 62, 79, 91, 70 }

test("commands: split lowercases the name and keeps argument case and spacing", function()
  local name, args = Commands.split("Read ARC-004")
  eq(name, "read", "name")
  eq(args, "ARC-004", "args")
  name, args = Commands.split("ping")
  eq(name, "ping", "bare name")
  eq(args, "", "no args")
  name, args = Commands.split("say   hi  there")
  eq(name, "say", "name with spaced args")
  eq(args, "hi  there", "internal spacing kept")
end)

test("commands: validate accepts the prompt set and rejects unsafe or long input", function()
  is_true(Commands.validate("read ARC-004"), "normal command")
  is_true(Commands.validate("a.b_c:d/e"), "allowed punctuation")
  is_true(Commands.validate(string.rep("a", 40)), "40 characters")
  is_true(not Commands.validate("say #hi"), "hash")
  is_true(not Commands.validate("[status]"), "brackets")
  is_true(not Commands.validate("$x"), "dollar")
  is_true(not Commands.validate('"q"'), "quotes")
  is_true(not Commands.validate("100%"), "percent")
  is_true(not Commands.validate(string.rep("a", 41)), "41 characters")
end)

test("commands: sanitize_display replaces unsafe characters and truncates", function()
  eq(Commands.sanitize_display("a#b[c]"), "a?b?c?", "replacement")
  eq(#Commands.sanitize_display(string.rep("x", 100)), 40, "truncated")
end)

test("commands: format_uptime matches the skin layout and clamps negative time", function()
  eq(Commands.format_uptime(41670789), "00482D 07H 13M 09S", "482 days 7h 13m 9s")
  eq(Commands.format_uptime(0), "00000D 00H 00M 00S", "zero")
  eq(Commands.format_uptime(-5), "00000D 00H 00M 00S", "clock moved backward")
end)

test("commands: take_due releases entries in order and keeps the rest", function()
  local pending = {
    { due = 5, text = "a" }, { due = 10, text = "b" }, { due = 15, text = "c" },
  }
  local ready, remaining = Commands.take_due(pending, 10)
  eq(#ready, 2, "ready count")
  eq(ready[2].text, "b", "order kept")
  eq(#remaining, 1, "remaining count")
  eq(remaining[1].text, "c", "remaining entry")
end)

test("commands: blank input produces no output and no echo", function()
  local result = Commands.submit("   ", ctx_for(HEALTHY))
  eq(result.echo, nil, "echo")
  eq(#result.lines, 0, "lines")
end)

test("commands: STATUS is case-insensitive and reports operational state", function()
  local result = Commands.submit("  STATUS  ", ctx_for(HEALTHY))
  eq(result.echo, "status", "normalized echo")
  is_true(texts(result.lines):find("COGNITIVE INTEGRITY", 1, true) ~= nil, "cognition label")
  is_true(texts(result.lines):find("62%", 1, true) ~= nil, "cognition value")
  eq(result.lines[#result.lines].text, "STATUS: OPERATIONAL", "overall state")
end)

test("commands: status reports the worst subsystem state", function()
  local degraded = Commands.submit("status", ctx_for({ 62, 45, 91, 70 }))
  eq(degraded.lines[#degraded.lines].text, "STATUS: DEGRADED", "degraded")
  local critical = Commands.submit("status", ctx_for({ 62, 24, 91, 70 }))
  eq(critical.lines[#critical.lines].text, "STATUS: CRITICAL", "critical")
end)

test("commands: invalid input is rejected with an error and not echoed", function()
  local result = Commands.submit("say #hi", ctx_for(HEALTHY))
  eq(result.echo, nil, "no echo for unsafe input")
  eq(result.lines[1].category, "ERR", "category")
  is_true(result.lines[1].text:find("^INVALID CHARACTERS") ~= nil, "message")
end)

test("commands: unknown command is echoed and reports a readable error", function()
  local result = Commands.submit("frobnicate now", ctx_for(HEALTHY))
  eq(result.echo, "frobnicate now", "echo")
  eq(result.lines[1].category, "ERR", "category")
  eq(result.lines[1].text, "UNKNOWN COMMAND: FROBNICATE. TYPE HELP.", "message")
end)

test("commands: help lists exactly the documented commands and no hidden ones", function()
  local result = Commands.submit("help", ctx_for(HEALTHY))
  local joined = texts(result.lines)
  for _, name in ipairs({ "HELP", "STATUS", "DIAGNOSTIC", "IDENTIFY", "ARCHIVE", "READ", "PING", "UPTIME", "CLEAR" }) do
    is_true(joined:find(name, 1, true) ~= nil, "missing " .. name)
  end
  eq(#result.lines, 1 + #definitions.documented, "one row per documented command")
  for _, h in ipairs(definitions.hidden) do
    is_true(joined:find("\n" .. h.name:upper(), 1, true) == nil, h.name .. " must be hidden")
  end
end)

test("commands: clear requests a buffer clear and confirms", function()
  local result = Commands.submit("clear", ctx_for(HEALTHY))
  eq(result.clear, true, "clear flag")
  eq(result.lines[1].text, "BUFFER CLEARED.", "confirmation")
end)

test("commands: ping returns the handshake lines", function()
  local result = Commands.submit("ping", ctx_for(HEALTHY))
  eq(#result.lines, 3, "line count")
  eq(result.lines[2].text, "ACKNOWLEDGED.", "acknowledgement")
end)

test("commands: uptime shows time since activation", function()
  local result = Commands.submit("uptime", ctx_for(HEALTHY, 41670789, 0))
  eq(result.lines[1].text, "TERMINAL UPTIME: 00482D 07H 13M 09S", "uptime text")
end)

test("commands: diagnostic queues timed lines with increasing delays and a summary", function()
  local result = Commands.submit("diagnostic", ctx_for(HEALTHY))
  eq(result.lines[1].text, "INITIATING SYSTEM DIAGNOSTIC...", "start line")
  eq(#result.pending, 14, "8 checks + 6 summary lines")
  eq(result.pending[1].delay, 1, "first delay")
  for i = 2, #result.pending do
    is_true(result.pending[i].delay > result.pending[i - 1].delay, "delay order at " .. i)
  end
  is_true(result.pending[1].text:find("^%[01%] COGNITIVE ARRAY") ~= nil, "first check")
  is_true(texts(result.pending):find("4 ANOMALIES DETECTED.", 1, true) ~= nil, "anomaly count")
end)

test("commands: identify returns the identification lines", function()
  local result = Commands.submit("identify", ctx_for(HEALTHY))
  eq(result.lines[1].text, "IDENTIFICATION REQUEST RECEIVED", "first line")
  eq(#result.lines, 5, "line count")
end)

test("commands: shortcuts allow only the quick-control commands", function()
  for _, name in ipairs({ "status", "archive", "help", "clear" }) do
    is_true(Commands.SHORTCUTS[name], name)
  end
  for _, name in ipairs({ "diagnostic", "identify", "ping", "uptime", "read" }) do
    eq(Commands.SHORTCUTS[name], nil, name .. " has no quick control")
  end
  for _, h in ipairs(definitions.hidden) do
    eq(Commands.SHORTCUTS[h.name], nil, h.name .. " must not be a shortcut")
  end
end)

-- ---------------------------------------------------------------- Archives

local function discovered_ids(state)
  local out = {}
  for _, r in ipairs(Archives.list(state)) do out[#out + 1] = r.id end
  return table.concat(out, ",")
end

test("archives: authored records validate, number at least eight, and mix open and locked", function()
  is_true(#archiveRecords >= 8, "at least eight records")
  local state = Archives.new(archiveRecords)
  local open = #Archives.list(state)
  is_true(open >= 2, "some records readable at start")
  is_true(open < #archiveRecords, "some records locked at start")
end)

test("archives: every locked record has exactly one unlock path and every unlock is valid", function()
  local unlocks = {}
  for _, m in ipairs(messages) do
    if m.discovers then unlocks[m.discovers] = (unlocks[m.discovers] or 0) + 1 end
  end
  for _, h in ipairs(definitions.hidden) do
    if h.unlocks then unlocks[h.unlocks] = (unlocks[h.unlocks] or 0) + 1 end
  end
  local ids = archive_ids()
  for id in pairs(unlocks) do is_true(ids[id], "unlock targets unknown record " .. id) end
  for _, r in ipairs(archiveRecords) do
    if r.discovered then
      eq(unlocks[r.id], nil, r.id .. " is open and must not also be an unlock target")
    else
      eq(unlocks[r.id], 1, r.id .. " must have exactly one unlock path")
    end
  end
end)

test("archives: validation rejects bad ids, classes, integrity, and body text", function()
  local function rejects(record, what)
    local ok = pcall(Archives.validate, { record })
    eq(ok, false, what)
  end
  local base = { id = "ARC-001", title = "T", class = "PUBLIC", origin = "O", integrity = 50, discovered = true, body = { "x" } }
  local function with(field, value)
    local r = {}
    for k, v in pairs(base) do r[k] = v end
    r[field] = value
    return r
  end
  rejects(with("id", "ARC-1"), "short id")
  rejects(with("class", "SECRET"), "unknown class")
  rejects(with("integrity", 101), "integrity range")
  rejects(with("integrity", 50.5), "integrity integer")
  rejects(with("discovered", "yes"), "discovered type")
  rejects(with("body", {}), "empty body")
  rejects(with("body", { "has # char" }), "hash in body")
  rejects(with("title", string.rep("x", 31)), "long title")
  local ok = pcall(Archives.validate, { base, with("id", "ARC-001") })
  eq(ok, false, "duplicate id")
end)

test("archives: identifiers normalize from several typed forms", function()
  eq(Archives.normalize_id("ARC-004"), "ARC-004", "canonical")
  eq(Archives.normalize_id("arc-004"), "ARC-004", "lowercase")
  eq(Archives.normalize_id("arc 4"), "ARC-004", "space and short number")
  eq(Archives.normalize_id("004"), "ARC-004", "digits only")
  eq(Archives.normalize_id("4"), "ARC-004", "single digit")
  eq(Archives.normalize_id("ARC-1000"), nil, "too large")
  eq(Archives.normalize_id("record"), nil, "not an id")
  eq(Archives.normalize_id(""), nil, "empty")
end)

test("archives: read distinguishes invalid, unknown, locked, and discovered", function()
  local state = Archives.new(archiveRecords)
  local r, why = Archives.read(state, "bogus")
  eq(r, nil, "invalid record"); eq(why, "invalid", "invalid reason")
  r, why = Archives.read(state, "ARC-999")
  eq(r, nil, "unknown record"); eq(why, "unknown", "unknown reason")
  r, why = Archives.read(state, "ARC-008")
  eq(r, nil, "locked record"); eq(why, "locked", "locked reason")
  r = Archives.read(state, "arc-001")
  eq(r and r.id, "ARC-001", "open record")
end)

test("archives: discover reports new, repeat, and unknown and updates the list", function()
  local state = Archives.new(archiveRecords)
  local before = discovered_ids(state)
  eq(Archives.discover(state, "ARC-008"), true, "first discovery")
  eq(Archives.discover(state, "ARC-008"), false, "repeat discovery")
  eq(Archives.discover(state, "ARC-999"), nil, "unknown id")
  is_true(discovered_ids(state) ~= before, "list changed")
  is_true(discovered_ids(state):find("ARC-008", 1, true) ~= nil, "list contains new record")
  is_true(Archives.is_discovered(state, "ARC-008"), "is_discovered")
end)

test("archives: rendered index and record lines fit the buffer text column", function()
  local state = Archives.new(archiveRecords)
  for _, r in ipairs(archiveRecords) do Archives.discover(state, r.id) end
  local index = Archives.render_index(state)
  eq(index[1].text, "---[ RECOVERED ARCHIVES ]" .. string.rep("-", Archives.TEXT_WIDTH - 25), "index rule width")
  eq(#index, 2 + #archiveRecords + 1, "index rows")
  is_true(index[2].text:find("^ID       CLASS      TITLE") ~= nil, "index header")
  for _, line in ipairs(index) do
    is_true(#line.text <= Archives.TEXT_WIDTH, "index line fits: " .. line.text)
  end
  for _, r in ipairs(archiveRecords) do
    local header, body = Archives.render_record(r)
    eq(#header[1].text, Archives.TEXT_WIDTH, r.id .. " box width")
    eq(#header[5].text, Archives.TEXT_WIDTH, r.id .. " begin rule width")
    is_true(header[1].text:find("ARCHIVE RECORD: " .. r.id, 1, true) ~= nil, r.id .. " box title")
    eq(header[4].text, string.format("INTEGRITY: %d%%", r.integrity), r.id .. " integrity")
    local last = body[#body]
    if r.integrity < Archives.COMPROMISED_BELOW then
      eq(last.category, "WRN", r.id .. " compromised warning")
      eq(body[#body - 1].text:sub(1, 19), "---[ END RECORD ]--", r.id .. " end rule before warning")
    else
      eq(last.text:sub(1, 19), "---[ END RECORD ]--", r.id .. " end rule last")
    end
    for _, line in ipairs(header) do
      is_true(#line.text <= Archives.TEXT_WIDTH, r.id .. " header fits")
    end
    -- Body paragraphs wrap on display; check the wrap produces no overflow.
    for _, line in ipairs(body) do
      for _, part in ipairs(Presentation.wrap(line.text, Archives.TEXT_WIDTH)) do
        is_true(#part <= Archives.TEXT_WIDTH, r.id .. " body wraps")
      end
    end
  end
end)

test("archives: empty index says so", function()
  local state = Archives.new({ { id = "ARC-001", title = "T", class = "PUBLIC", origin = "O", integrity = 90, discovered = false, body = { "x" } } })
  local index = Archives.render_index(state)
  eq(#index, 2, "rule plus notice")
  eq(index[2].text, "NO RECORDS RECOVERED.", "notice")
end)

-- ---------------------------------------------------------------- Archive and hidden commands

test("commands: archive lists only discovered records and prompts for read", function()
  local ctx = ctx_for(HEALTHY)
  local result = Commands.submit("archive", ctx)
  eq(result.echo, "archive", "echo")
  local joined = texts(result.lines)
  is_true(joined:find("RECOVERED ARCHIVES", 1, true) ~= nil, "heading")
  is_true(joined:find("ARC-001", 1, true) ~= nil, "open record listed")
  is_true(joined:find("ARC-008", 1, true) == nil, "locked record not listed")
  is_true(joined:find("Use READ <ID> to retrieve a record.", 1, true) ~= nil, "prompt")
end)

test("commands: read without an id, with a bad id, and with a locked id gives readable errors", function()
  local ctx = ctx_for(HEALTHY)
  local result = Commands.submit("read", ctx)
  eq(result.lines[1].category, "ERR", "missing id category")
  eq(result.lines[1].text, "RECORD IDENTIFIER REQUIRED. USE READ <ID>.", "missing id")
  result = Commands.submit("read nonsense", ctx)
  eq(result.lines[1].text, "INVALID RECORD IDENTIFIER: NONSENSE.", "invalid id")
  result = Commands.submit("read ARC-999", ctx)
  eq(result.lines[1].text, "NO RECORD ARC-999 IN ARCHIVE INDEX.", "unknown id")
  result = Commands.submit("read ARC-008", ctx)
  eq(result.lines[1].text, "RECORD ARC-008 NOT RECOVERED. ACCESS DENIED.", "locked id")
  eq(#result.pending, 0, "locked record streams nothing")
end)

test("commands: read streams a discovered record with the header first", function()
  local ctx = ctx_for(HEALTHY)
  local result = Commands.submit("Read arc-001", ctx)
  eq(result.echo, "read arc-001", "echo keeps argument case")
  eq(#result.lines, 5, "header shown at once")
  is_true(result.lines[1].text:find("ARCHIVE RECORD: ARC-001", 1, true) ~= nil, "box")
  eq(result.lines[2].text, "CLASSIFICATION: PUBLIC", "class")
  is_true(#result.pending >= 2, "body streamed")
  eq(result.pending[1].delay, 1, "first body delay")
  for i = 2, #result.pending do
    is_true(result.pending[i].delay > result.pending[i - 1].delay, "delay order at " .. i)
  end
  is_true(result.pending[#result.pending].text:find("END RECORD", 1, true) ~= nil, "ends with rule")
end)

test("commands: a compromised record ends with a warning", function()
  local ctx = ctx_for(HEALTHY)
  Archives.discover(ctx.archives, "ARC-008")
  local result = Commands.submit("read 8", ctx)
  local last = result.pending[#result.pending]
  eq(last.category, "WRN", "warning category")
  eq(last.text, "WARNING: Record integrity compromised.", "warning text")
end)

test("commands: hidden commands run, unlock their record once, and are then readable", function()
  local ctx = ctx_for(HEALTHY)
  local result = Commands.submit("recall", ctx)
  eq(result.echo, "recall", "echo")
  eq(result.lines[1].text, "MANUAL RECALL INITIATED.", "authored first line")
  eq(result.lines[#result.lines].text, "RECORD ARC-008 RECOVERED. USE READ ARC-008.", "unlock notice")
  is_true(Archives.is_discovered(ctx.archives, "ARC-008"), "record unlocked")
  result = Commands.submit("RECALL", ctx)
  eq(result.lines[#result.lines].text, "RECORD ARC-008 ALREADY INDEXED.", "repeat notice")
  result = Commands.submit("read ARC-008", ctx)
  eq(#result.lines, 5, "record now readable")
end)

test("commands: hidden command arguments match by value and fall back with substitution", function()
  local ctx = ctx_for(HEALTHY)
  local result = Commands.submit("sector 14", ctx)
  is_true(Archives.is_discovered(ctx.archives, "ARC-006"), "14 matches 014")
  eq(result.lines[1].text, "POLLING SECTOR 014...", "authored line")
  result = Commands.submit("sector 022", ctx)
  eq(result.lines[1].text, "POLLING SECTOR 022...", "argument substituted")
  eq(result.lines[2].text, "Sector 022: no anomaly logged.", "fallback text")
  eq(result.lines[#result.lines].text, "Sector 022: no anomaly logged.", "no unlock notice on fallback")
  result = Commands.submit("sector", ctx)
  eq(result.lines[1].category, "ERR", "missing argument category")
  eq(result.lines[1].text, "SECTOR REQUIRES AN ARGUMENT.", "missing argument")
end)

test("commands: every hidden command is clued in a transmission or archive and unlocks via dispatch", function()
  local corpus = {}
  for _, m in ipairs(messages) do corpus[#corpus + 1] = m.text:lower() end
  for _, r in ipairs(archiveRecords) do
    for _, p in ipairs(r.body) do corpus[#corpus + 1] = p:lower() end
  end
  local text = table.concat(corpus, "\n")
  local seen = {}
  local count = 0
  for _, h in ipairs(definitions.hidden) do
    if not seen[h.name] then
      seen[h.name] = true
      count = count + 1
      is_true(text:find(h.name, 1, true) ~= nil, h.name .. " needs a clue in authored content")
    end
    if h.unlocks then
      local ctx = ctx_for(HEALTHY)
      local input = h.arg and (h.name .. " " .. h.arg) or h.name
      Commands.submit(input, ctx)
      is_true(Archives.is_discovered(ctx.archives, h.unlocks), input .. " unlocks " .. h.unlocks)
    end
  end
  is_true(count >= 3, "at least three hidden commands")
end)

test("commands: definitions reject collisions with documented handlers and unknown unlocks", function()
  local ids = archive_ids()
  local ok = pcall(Commands.validate_definitions, {
    documented = definitions.documented,
    hidden = { { name = "help", lines = { { "SYS", "x" } } } },
  }, ids)
  eq(ok, false, "hidden must not shadow documented")
  ok = pcall(Commands.validate_definitions, {
    documented = definitions.documented,
    hidden = { { name = "ghost", lines = { { "SYS", "x" } }, unlocks = "ARC-999" } },
  }, ids)
  eq(ok, false, "unknown unlock rejected")
  ok = pcall(Commands.validate_definitions, {
    documented = { { name = "nosuch", summary = "x" } },
    hidden = {},
  }, ids)
  eq(ok, false, "documented command without handler rejected")
end)

test("transmissions: library has at least 60 messages and discovery entries are rare", function()
  is_true(#messages >= 60, "at least 60 messages")
  Transmissions.validate(messages)
  for _, m in ipairs(messages) do
    if m.discovers then
      is_true(m.oneTime == true, m.id .. " discovery message must be one-time")
      is_true(m.weight <= 1, m.id .. " discovery message must have weight 1")
    end
  end
  local bad = { { id = "x", text = "t", category = "SYS", weight = 1, discovers = "nope" } }
  eq(pcall(Transmissions.validate, bad), false, "discovers must look like an archive id")
end)

test("transmissions: a recorded discovery message carries its archive id into history", function()
  local state = Transmissions.new(tx_config(), messages, lcg(7), 0)
  local target
  for _, m in ipairs(messages) do
    if m.discovers then target = m break end
  end
  Transmissions.record(state, target, 10)
  eq(state.history[1].discovers, target.discovers, "history entry carries discovers")
end)

-- ---------------------------------------------------------------- report

print(("\n%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
