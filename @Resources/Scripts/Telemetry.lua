-- Cosmetic telemetry. Pure logic: no Rainmeter calls and no real system metrics.
-- Values drift by small bounded steps on a fixed schedule.

local Telemetry = {}

-- Colour variable per status (from Variables.inc).
Telemetry.STATUS_COLOR = {
  healthy = "ColPrimary",
  degraded = "ColWarning",
  critical = "ColCritical",
}

local function clamp(value, low, high)
  if value < low then return low end
  if value > high then return high end
  return value
end

-- config fields:
--   metrics   array of { id = string, initial = number }
--   min, max  bounds for every value (percent)
--   maxStep   largest change per step (integer)
--   interval  seconds between steps
--   healthy   value at or above which status is "healthy"
--   degraded  value at or above which status is "degraded" (below is "critical")
-- rng(low, high) returns an integer in [low, high] inclusive.
function Telemetry.new(config, rng, now)
  local state = {
    config = config,
    rng = rng or math.random,
    metrics = {},
    nextAt = now + config.interval,
  }
  for i, metric in ipairs(config.metrics) do
    state.metrics[i] = {
      id = metric.id,
      value = clamp(metric.initial, config.min, config.max),
    }
  end
  return state
end

-- Applies one bounded random step to every metric.
function Telemetry.step(state)
  local c = state.config
  for _, metric in ipairs(state.metrics) do
    local delta = state.rng(-c.maxStep, c.maxStep)
    metric.value = clamp(metric.value + delta, c.min, c.max)
  end
end

-- Steps the metrics when the interval has elapsed. Returns true when values changed.
-- If the clock moved backward, the next step is pulled back to one interval from now.
function Telemetry.tick(state, now)
  local interval = state.config.interval
  if state.nextAt > now + interval then
    state.nextAt = now + interval
  end
  if now < state.nextAt then
    return false
  end
  Telemetry.step(state)
  state.nextAt = now + interval
  return true
end

-- Maps a value to "healthy", "degraded" or "critical" using config thresholds.
function Telemetry.status(value, config)
  if value >= config.healthy then return "healthy" end
  if value >= config.degraded then return "degraded" end
  return "critical"
end

return Telemetry
