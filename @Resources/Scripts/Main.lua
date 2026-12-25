-- TERMINUS coordinator. Rainmeter calls Initialize once and Update on each skin update.
-- Pure logic lives in Scripts/*.lua. This file only reads configuration, runs the
-- modules, and writes changed meter text and colour through bangs.

local ROOT = nil -- Set in Initialize. SKIN is not available while this file is loaded.

-- Telemetry rows in display order. Meter names must match TERMINUS.ini.
local METRICS = {
  { id = "cognition", label = "COGNITION", meter = "IntegrityCognition", var = "TelInitCog" },
  { id = "memory", label = "MEMORY", meter = "IntegrityMemory", var = "TelInitMem" },
  { id = "structure", label = "STRUCTURE", meter = "IntegrityStructure", var = "TelInitStr" },
  { id = "comms", label = "COMMS", meter = "IntegrityComms", var = "TelInitCom" },
}

local App = nil

local function number_var(name, default)
  return tonumber(SKIN:GetVariable(name)) or default
end

-- Sets a meter's text and colour only when either differs from the last write.
-- Marks the app dirty so Update issues one redraw after all writes.
local function set_meter(app, meter, text, colorVar)
  local signature = text .. "|" .. colorVar
  if app.written[meter] == signature then
    return
  end
  app.written[meter] = signature
  SKIN:Bang("!SetOption", meter, "Text", text)
  SKIN:Bang("!SetOption", meter, "FontColor", SKIN:GetVariable(colorVar))
  SKIN:Bang("!UpdateMeter", meter)
  app.dirty = true
end

local function render_telemetry(app)
  for i, metric in ipairs(app.telemetry.metrics) do
    local def = METRICS[i]
    local status = app.Telemetry.status(metric.value, app.telemetryConfig)
    local text = app.Presentation.telemetry_line(
      def.label, metric.value, app.barCells, app.barStyle, app.labelWidth)
    set_meter(app, def.meter, text, app.Telemetry.STATUS_COLOR[status])
  end
end

local function render_history(app)
  local rows = app.Presentation.visible_rows(app.transmissions.history, app.transcriptRows)
  for i, row in ipairs(rows) do
    set_meter(app, string.format("Buffer%02d", i), row.text, row.colorVar)
  end
end

-- Adds one entry to the buffer.
local function add_entry(app, category, text, now)
  app.Transmissions.append(app.transmissions, category, text, now)
end

-- Moves timed output that is now due into the buffer.
local function release_pending(app, now)
  local ready
  ready, app.pending = app.Commands.take_due(app.pending, now)
  for _, item in ipairs(ready) do
    add_entry(app, item.category, item.text, now)
  end
end

-- Applies one command result: echo, optional clear, immediate lines, then timed lines.
local function apply_result(app, result, now)
  if result.echo then
    add_entry(app, "USR", SKIN:GetVariable("PromptLabel") .. " " .. result.echo, now)
  end
  if result.clear then
    app.Transmissions.clear_history(app.transmissions)
  end
  for _, line in ipairs(result.lines) do
    add_entry(app, line.category, line.text, now)
  end
  for _, item in ipairs(result.pending) do
    app.pending[#app.pending + 1] = {
      due = now + item.delay,
      category = item.category,
      text = item.text,
    }
  end
  app.dirty = true
end

-- Snapshot of the state that commands read. Telemetry values are copied so commands
-- cannot change them; the archive state is shared so commands can unlock records.
local function command_context(app, now)
  local metrics = {}
  for i, metric in ipairs(app.telemetry.metrics) do
    metrics[i] = { value = metric.value }
  end
  return {
    now = now,
    startedAt = app.startedAt,
    metrics = metrics,
    archives = app.archives,
    statusOf = function(value)
      return app.Telemetry.status(value, app.telemetryConfig)
    end,
  }
end

-- A transmission flagged with `discovers` unlocks its record the first time it is shown.
local function announce_discovery(app, id, now)
  if app.Archives.discover(app.archives, id) then
    add_entry(app, "MEM", "Archive record recovered: " .. id .. ". Use ARCHIVE.", now)
  end
end

local function run_command(app, raw)
  local now = os.time()
  local result = app.Commands.submit(raw, command_context(app, now))
  apply_result(app, result, now)
end

local function initialize_app()
  math.randomseed(os.time())

  local Presentation = dofile(ROOT .. "Scripts\\Presentation.lua")
  local Telemetry = dofile(ROOT .. "Scripts\\Telemetry.lua")
  local Transmissions = dofile(ROOT .. "Scripts\\Transmissions.lua")
  local Commands = dofile(ROOT .. "Scripts\\Commands.lua")
  local Archives = dofile(ROOT .. "Scripts\\Archives.lua")
  local messages = dofile(ROOT .. "Data\\Messages.lua")
  local archiveRecords = dofile(ROOT .. "Data\\Archives.lua")
  local definitions = dofile(ROOT .. "Data\\CommandDefinitions.lua")
  Commands.MAX_INPUT = number_var("InputMaxLength", Commands.MAX_INPUT)

  local archives = Archives.new(archiveRecords)
  Commands.configure(definitions, Archives, archives.byId)

  local now = os.time()
  local metrics = {}
  for _, def in ipairs(METRICS) do
    metrics[#metrics + 1] = { id = def.id, initial = number_var(def.var, 50) }
  end

  App = {
    Presentation = Presentation,
    Telemetry = Telemetry,
    Transmissions = Transmissions,
    Commands = Commands,
    Archives = Archives,
    archives = archives,
    startedAt = now,
    pending = {},
    barStyle = Presentation.BAR_STYLES[SKIN:GetVariable("BarStyle")] or Presentation.BAR_STYLES.ascii,
    barCells = number_var("BarCells", 20),
    labelWidth = number_var("BarLabelWidth", 13),
    transcriptRows = number_var("TranscriptRows", 9),
    written = {},
    dirty = false,
    historyVersion = -1,
  }

  App.telemetryConfig = {
    metrics = metrics,
    min = number_var("TelMin", 10),
    max = number_var("TelMax", 98),
    maxStep = number_var("TelMaxStep", 2),
    interval = number_var("TelInterval", 15),
    healthy = number_var("TelHealthy", 60),
    degraded = number_var("TelDegraded", 30),
  }
  App.telemetry = Telemetry.new(App.telemetryConfig, math.random, now)

  App.transmissions = Transmissions.new({
    minInterval = number_var("TransmitMin", 30),
    maxInterval = number_var("TransmitMax", 120),
    personalChance = number_var("PersonalChance", 0.03),
    maxHistory = number_var("MaxHistory", 100),
    recentExclude = number_var("RecentExclude", 5),
  }, messages, math.random, now)

  render_telemetry(App)
end

local function update_app()
  if App == nil then
    return 0
  end

  local now = os.time()
  App.Telemetry.tick(App.telemetry, now)
  local shown = App.Transmissions.tick(App.transmissions, now)
  if shown and shown.discovers then
    announce_discovery(App, shown.discovers, now)
  end
  release_pending(App, now)

  render_telemetry(App)
  if App.historyVersion ~= App.transmissions.version then
    App.historyVersion = App.transmissions.version
    render_history(App)
  end

  if App.dirty then
    App.dirty = false
    SKIN:Bang("!Redraw")
  end
  return 0
end

-- Called by quick-control meters. Only names in Commands.SHORTCUTS are accepted.
function RunShortcut(name)
  if App == nil or not App.Commands.SHORTCUTS[name] then
    return
  end
  run_command(App, name)
end

-- Called by the PromptInput meter on Enter. The typed text arrives in the PromptText
-- variable, so it is never part of the Lua command string. It is cleared after reading so
-- a stale value cannot be resubmitted. Commands.submit validates it before use.
function SubmitInput()
  if App == nil then
    return
  end
  local raw = SKIN:GetVariable("PromptText") or ""
  SKIN:Bang("!SetVariable", "PromptText", "")
  run_command(App, raw)
end

function Initialize()
  ROOT = SKIN:GetVariable("CURRENTPATH") .. "@Resources\\"
  initialize_app()
end

function Update()
  return update_app()
end
