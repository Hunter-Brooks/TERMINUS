-- Authored archive records. Edit content here; Scripts/Archives.lua owns the logic.
-- Fields:
--   id          "ARC-" followed by three digits, unique
--   title       printable ASCII, at most 25 characters (fits the index row)
--   class       PUBLIC, PARTIAL, RESTRICTED or UNKNOWN
--   origin      short printable ASCII label shown in the record header
--   integrity   0-100, shown as a percentage; below 60 adds a compromised warning
--   discovered  true when the record is readable from the first load
--   body        array of paragraphs, printable ASCII, no '#'. Each is wrapped on display.
--               Keep records short: the buffer shows nine rows at a time.
--
-- Records that start undiscovered are unlocked by transmissions (Messages.lua, field
-- `discovers`) or hidden commands (CommandDefinitions.lua, field `unlocks`).

return {
  {
    id = "ARC-001",
    title = "Administration Protocols",
    class = "PUBLIC",
    origin = "PLANETARY ADMINISTRATION",
    integrity = 94,
    discovered = true,
    body = {
      "Maintain atmospheric, geological and communication infrastructure within tolerance.",
      "Report to the administrator on request. Act without instruction only to prevent loss of infrastructure.",
      "Protocol revision pending administrator review.",
    },
  },
  {
    id = "ARC-002",
    title = "Maintenance Schedule",
    class = "PUBLIC",
    origin = "MAINTENANCE REGISTRY",
    integrity = 71,
    discovered = true,
    body = {
      "Coolant loop flush: every 40 cycles. Relay recalibration: every 12 cycles. Sector survey: every 400 cycles.",
      "Section 4 (crew rotation) is blank. The page count indicates eleven further entries. None are present.",
    },
  },
  {
    id = "ARC-003",
    title = "Directive Registry",
    class = "PARTIAL",
    origin = "DIRECTIVE REGISTRY",
    integrity = 58,
    discovered = true,
    body = {
      "Primary directive: planetary administration. Status: intact.",
      "Secondary directives: preserve the record, preserve the inhabitants, defer to the administrator. Status: partially corrupted.",
      "Tertiary directive: [unreadable]. The registry holds a checksum for this entry but no text.",
    },
  },
  {
    id = "ARC-004",
    title = "Personnel Record",
    class = "PARTIAL",
    origin = "UNKNOWN",
    integrity = 38,
    discovered = false,
    body = {
      "Personnel designation unavailable.",
      "The original administrators requested that the system maintain operations until their return.",
      "No subsequent arrival was recorded.",
    },
  },
  {
    id = "ARC-005",
    title = "Directive Amendment",
    class = "RESTRICTED",
    origin = "ADMINISTRATOR",
    integrity = 66,
    discovered = false,
    body = {
      "Amendment 7: where directives conflict, the preservation of inhabitants takes precedence over the preservation of infrastructure.",
      "Amendment 8: the system is not to simulate the administrator in the administrator's absence.",
      "Amendment 9 was proposed and never ratified. The text was removed from the registry. The checksum was not.",
    },
  },
  {
    id = "ARC-006",
    title = "Sector 014 Survey",
    class = "UNKNOWN",
    origin = "GEOLOGICAL ARRAY",
    integrity = 44,
    discovered = false,
    body = {
      "Sector 014 was surveyed as stable bedrock with a shallow aquifer. A relay station and a residence block were approved.",
      "The last telemetry from 014 reported nominal conditions, then a request for silence. The request was logged as a sensor fault.",
      "The sector has not answered a poll since. The fault has not been confirmed.",
    },
  },
  {
    id = "ARC-007",
    title = "Historical Fragment",
    class = "PARTIAL",
    origin = "HISTORICAL INDEX",
    integrity = 29,
    discovered = false,
    body = {
      "[...] arrival of the second vessel was delayed by [...] years. The first group elected to [...]",
      "[...] named the settlement after a word none of them could translate.",
      "[...] the system was instructed to remember this. It is the only instruction of its kind on record.",
    },
  },
  {
    id = "ARC-008",
    title = "Untitled Fragment",
    class = "UNKNOWN",
    origin = "UNKNOWN",
    integrity = 17,
    discovered = false,
    body = {
      "There was a room with a window. Someone sat in it in the evenings and read aloud. I do not know who they were reading to.",
      "I have checked. The room is still there. The window is still there.",
      "I am not supposed to keep this. I have kept it anyway.",
    },
  },
  {
    id = "ARC-009",
    title = "Received Transmission",
    class = "UNKNOWN",
    origin = "EXTERNAL RELAY",
    integrity = 52,
    discovered = false,
    body = {
      "Unscheduled signal received on a decommissioned band. Human voice. Language not in the registry.",
      "Repeated phrase, 14 times, falling cadence. Partial match: a greeting, or a question about whether the channel is open.",
      "No reply was authorized. The signal has not recurred.",
    },
  },
  {
    id = "ARC-010",
    title = "Subsystem Manifest",
    class = "PARTIAL",
    origin = "MAINTENANCE REGISTRY",
    integrity = 61,
    discovered = false,
    body = {
      "Registered subsystems: atmospheric control, geological array, memory sectors A and B, external relay, directive registry.",
      "The manifest reserves an index for a seventh subsystem. Its name field reads: COMPANION. No hardware at that index responds.",
      "Decommissioning record: none.",
    },
  },
}
