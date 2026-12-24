-- Authored transmission definitions (seed set; the full library arrives in a later phase).
-- Fields:
--   id        unique string
--   text      printable ASCII, 1-200 characters, no '#'
--   category  SYS, DIA, MNT, COM, MEM, WRN, ERR or ??? (personal pool)
--   weight    positive integer; higher is picked more often
--   cooldown  optional seconds before the same message may repeat
--   oneTime   optional; emitted at most once per skin load

return {
  { id = "sys_relay_sync", text = "Atmospheric relay synchronized.", category = "SYS", weight = 3, cooldown = 600 },
  { id = "sys_directive", text = "Primary directive remains unchanged.", category = "SYS", weight = 2 },
  { id = "sys_survey_array", text = "Geological monitoring array operational.", category = "SYS", weight = 2 },
  { id = "dia_sweep", text = "Diagnostic sweep complete. No anomalies logged.", category = "DIA", weight = 2, cooldown = 300 },
  { id = "mnt_cycle", text = "Maintenance cycle initiated.", category = "MNT", weight = 2 },
  { id = "mnt_coolant", text = "Coolant loop flushed.", category = "MNT", weight = 1 },
  { id = "com_observation", text = "External observation request received.", category = "COM", weight = 2 },
  { id = "com_settlement", text = "Unrecognized settlement designation.", category = "COM", weight = 1 },
  { id = "com_handshake", text = "Signal handshake timed out.", category = "COM", weight = 1 },
  { id = "mem_reference", text = "Historical reference unavailable.", category = "MEM", weight = 2 },
  { id = "mem_recovery", text = "Attempting archive recovery...", category = "MEM", weight = 2, cooldown = 900 },
  { id = "wrn_unresponsive", text = "Sector 014 remains unresponsive.", category = "WRN", weight = 2, cooldown = 900 },
  { id = "wrn_power", text = "Power draw above nominal in sector 022.", category = "WRN", weight = 1 },
  { id = "err_index", text = "Fragmented memory index.", category = "ERR", weight = 1, cooldown = 1200 },
  { id = "err_auth", text = "Authorization records incomplete.", category = "ERR", weight = 1, cooldown = 1200 },
  { id = "prs_still_there", text = "Are you still there?", category = "???", weight = 1, cooldown = 1800 },
  { id = "prs_this_place", text = "I remember this place. I cannot remember why.", category = "???", weight = 1, cooldown = 1800 },
  { id = "prs_more_of_us", text = "There used to be more of us.", category = "???", weight = 1, oneTime = true },
}
