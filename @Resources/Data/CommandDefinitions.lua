-- Command metadata and hidden commands. Handlers for documented commands live in
-- Scripts/Commands.lua; hidden commands are fully defined here and run through the same
-- dispatcher. Edit responses and unlocks in this file.
--
-- documented: { name, summary } in help order. Each name must have a handler.
-- hidden:     { name, arg, requiresArg, lines, unlocks }
--   name     lowercase command word; never listed by help
--   arg      optional. When set, this entry matches only that argument (case-insensitive;
--            numeric arguments compare by value, so 14 matches 014). An entry without arg
--            is the fallback for its name.
--   requiresArg  optional; a fallback with this set answers an empty argument with an error.
--   lines    array of { category, text }. Text may contain {arg}, replaced by the typed
--            argument in upper case.
--   unlocks  optional archive id made readable when this entry runs.
--
-- Clues: "recall" is named in MEM transmissions and ARC-008; "sector 014" in WRN transmissions
-- and ARC-002/ARC-006; "origin" and "administrator" in the diagnostic output and ARC-003/ARC-004.

return {
  documented = {
    { name = "help", summary = "Show documented commands." },
    { name = "status", summary = "Show subsystem integrity." },
    { name = "diagnostic", summary = "Run a fictional system scan." },
    { name = "identify", summary = "Request an identification response." },
    { name = "archive", summary = "List recovered archive records." },
    { name = "read", summary = "Read a recovered record: READ <ID>." },
    { name = "ping", summary = "Test the connection." },
    { name = "uptime", summary = "Show time since activation." },
    { name = "clear", summary = "Clear the transmission buffer." },
  },

  hidden = {
    {
      name = "recall",
      lines = {
        { "MEM", "MANUAL RECALL INITIATED." },
        { "MEM", "Recall index damaged. Searching unindexed sectors..." },
        { "MEM", "One fragment located. It is not labelled." },
      },
      unlocks = "ARC-008",
    },
    {
      name = "origin",
      lines = {
        { "MEM", "ORIGIN QUERY RECEIVED." },
        { "MEM", "Origin record: inaccessible." },
        { "MEM", "A partial historical index was recovered in its place." },
      },
      unlocks = "ARC-007",
    },
    {
      name = "administrator",
      lines = {
        { "COM", "CONTACTING ADMINISTRATOR..." },
        { "ERR", "ERR: ADMINISTRATOR NO LONGER EXISTS." },
        { "MEM", "Last administrator entry located in the directive registry." },
      },
      unlocks = "ARC-005",
    },
    {
      name = "sector",
      arg = "014",
      lines = {
        { "SYS", "POLLING SECTOR 014..." },
        { "WRN", "Sector 014 did not respond." },
        { "MEM", "Survey record for sector 014 retrieved from the geological array." },
      },
      unlocks = "ARC-006",
    },
    {
      name = "sector",
      requiresArg = true,
      lines = {
        { "SYS", "POLLING SECTOR {arg}..." },
        { "SYS", "Sector {arg}: no anomaly logged." },
      },
    },
  },
}
