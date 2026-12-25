-- Transmission selection and history. Pure logic: no Rainmeter calls.
-- Selection is weighted, excludes recently used and cooling-down entries, and keeps
-- personal messages rare. History is bounded.

local Transmissions = {}

Transmissions.PERSONAL = "???"

Transmissions.CATEGORIES = {
  SYS = true, DIA = true, MNT = true, COM = true,
  MEM = true, WRN = true, ERR = true, ["???"] = true,
}

-- Personal roll resolution: 10000 ticks, so 0.03 maps to 300 of 10000.
local ROLL_RESOLUTION = 10000

-- Checks authored message definitions. Errors on the first invalid entry.
function Transmissions.validate(messages)
  local seen = {}
  for i, m in ipairs(messages) do
    local label = tostring(m.id or ("#" .. i))
    if type(m.id) ~= "string" or m.id == "" then
      error("message " .. i .. ": missing id", 0)
    end
    if seen[m.id] then
      error(label .. ": duplicate id", 0)
    end
    seen[m.id] = true
    if type(m.text) ~= "string" or m.text == "" then
      error(label .. ": missing text", 0)
    end
    if #m.text > 200 then
      error(label .. ": text longer than 200 characters", 0)
    end
    if m.text:find("[^\32-\126]") then
      error(label .. ": text must be printable ASCII", 0)
    end
    if m.text:find("#", 1, true) then
      error(label .. ": text must not contain '#'", 0)
    end
    if not Transmissions.CATEGORIES[m.category] then
      error(label .. ": unknown category", 0)
    end
    if type(m.weight) ~= "number" or m.weight < 1 or m.weight ~= math.floor(m.weight) then
      error(label .. ": weight must be a positive integer", 0)
    end
    if m.cooldown ~= nil and (type(m.cooldown) ~= "number" or m.cooldown < 0) then
      error(label .. ": cooldown must be a number >= 0", 0)
    end
    if m.discovers ~= nil and (type(m.discovers) ~= "string" or not m.discovers:match("^ARC%-%d%d%d$")) then
      error(label .. ": discovers must be an archive id like ARC-001", 0)
    end
  end
  return true
end

-- config fields:
--   minInterval, maxInterval  seconds between transmissions (integers)
--   personalChance            fraction of picks drawn from the personal pool (0-1)
--   maxHistory                history entries kept
--   recentExclude             number of most recent ids excluded from selection
--   formatTime                optional function(epoch) -> "HH:MM:SS"
-- rng(low, high) returns an integer in [low, high] inclusive.
function Transmissions.new(config, messages, rng, now)
  Transmissions.validate(messages)
  local state = {
    config = config,
    messages = messages,
    rng = rng or math.random,
    formatTime = config.formatTime or function(t) return os.date("%H:%M:%S", t) end,
    personalThreshold = math.floor(config.personalChance * ROLL_RESOLUTION + 0.5),
    history = {},
    recent = {},
    lastUsed = {},
    usedOnce = {},
    version = 0,
    nextAt = 0,
  }
  state.nextAt = now + state.rng(config.minInterval, config.maxInterval)
  return state
end

local function is_recent(state, id)
  for _, recentId in ipairs(state.recent) do
    if recentId == id then return true end
  end
  return false
end

local function is_eligible(state, m, now, allowRecent)
  if m.oneTime and state.usedOnce[m.id] then return false end
  local last = state.lastUsed[m.id]
  if m.cooldown and last and now - last < m.cooldown then return false end
  if not allowRecent and is_recent(state, m.id) then return false end
  return true
end

local function weighted_pick(state, pool)
  local total = 0
  for _, m in ipairs(pool) do total = total + m.weight end
  local roll = state.rng(1, total)
  for _, m in ipairs(pool) do
    if roll <= m.weight then return m end
    roll = roll - m.weight
  end
  return pool[#pool]
end

local function build_pool(state, now, allowRecent, personal)
  local pool = {}
  for _, m in ipairs(state.messages) do
    local isPersonal = m.category == Transmissions.PERSONAL
    if isPersonal == personal and is_eligible(state, m, now, allowRecent) then
      pool[#pool + 1] = m
    end
  end
  return pool
end

-- Chooses the next message without recording it. Returns nil when nothing is eligible.
-- Search order: preferred pool, then the other pool; recent exclusion is relaxed last.
function Transmissions.choose(state, now)
  local wantPersonal = state.rng(1, ROLL_RESOLUTION) <= state.personalThreshold
  local first = wantPersonal
  for _, allowRecent in ipairs({ false, true }) do
    for _, personal in ipairs({ first, not first }) do
      local pool = build_pool(state, now, allowRecent, personal)
      if #pool > 0 then
        return weighted_pick(state, pool)
      end
    end
  end
  return nil
end

-- Records a transmission in history and updates exclusion state.
function Transmissions.record(state, m, now)
  state.lastUsed[m.id] = now
  if m.oneTime then state.usedOnce[m.id] = true end

  state.recent[#state.recent + 1] = m.id
  while #state.recent > state.config.recentExclude do
    table.remove(state.recent, 1)
  end

  state.history[#state.history + 1] = {
    stamp = state.formatTime(now),
    category = m.category,
    text = m.text,
    id = m.id,
    discovers = m.discovers,
  }
  while #state.history > state.config.maxHistory do
    table.remove(state.history, 1)
  end
  state.version = state.version + 1
end

-- Adds a plain entry (command echo or result) to the visible history. Selection,
-- cooldown, and one-time state are not changed.
function Transmissions.append(state, category, text, now)
  state.history[#state.history + 1] = {
    stamp = state.formatTime(now),
    category = category,
    text = text,
  }
  while #state.history > state.config.maxHistory do
    table.remove(state.history, 1)
  end
  state.version = state.version + 1
end

-- Empties the visible history. Selection, cooldown, and one-time state are kept.
function Transmissions.clear_history(state)
  state.history = {}
  state.version = state.version + 1
end

-- Emits a transmission when due. Returns the new history entry, or nil.
-- If the clock moved backward, the next time is pulled back to one maximum interval from now.
function Transmissions.tick(state, now)
  local c = state.config
  if state.nextAt > now + c.maxInterval then
    state.nextAt = now + c.maxInterval
  end
  if now < state.nextAt then
    return nil
  end
  state.nextAt = now + state.rng(c.minInterval, c.maxInterval)
  local m = Transmissions.choose(state, now)
  if not m then
    return nil
  end
  Transmissions.record(state, m, now)
  return state.history[#state.history]
end

return Transmissions
