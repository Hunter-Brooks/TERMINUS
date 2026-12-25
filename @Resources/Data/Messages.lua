-- Authored transmission library. Edit content here; Scripts/Transmissions.lua owns selection.
-- Fields:
--   id        unique string
--   text      printable ASCII, 1-200 characters, no '#'
--   category  SYS, DIA, MNT, COM, MEM, WRN, ERR or ??? (personal pool)
--   weight    positive integer; higher is picked more often
--   cooldown  optional seconds before the same message may repeat
--   oneTime   optional; emitted at most once per skin load
--   discovers optional archive id (Data/Archives.lua) unlocked when this message is shown
--
-- Most messages are routine. Personal (???) messages are rare by configuration. A few
-- messages carry clues to hidden commands (recall, sector 014, origin, administrator).

return {
  -- Routine operations
  { id = "sys_relay_sync", text = "Atmospheric relay synchronized.", category = "SYS", weight = 3, cooldown = 600 },
  { id = "sys_directive", text = "Primary directive remains unchanged.", category = "SYS", weight = 2 },
  { id = "sys_survey_array", text = "Geological monitoring array operational.", category = "SYS", weight = 2 },
  { id = "sys_poll_cycle", text = "Sector poll cycle complete. 21 of 22 sectors responding.", category = "SYS", weight = 3, cooldown = 300 },
  { id = "sys_pressure", text = "Atmospheric pressure within tolerance.", category = "SYS", weight = 3 },
  { id = "sys_humidity", text = "Humidity regulation nominal.", category = "SYS", weight = 2 },
  { id = "sys_seismic", text = "Seismic activity: none recorded this cycle.", category = "SYS", weight = 2 },
  { id = "sys_relay_check", text = "External relay carrier present. No traffic.", category = "SYS", weight = 2 },
  { id = "sys_power_nominal", text = "Power distribution nominal across 21 sectors.", category = "SYS", weight = 2 },
  { id = "sys_log_rotate", text = "Operational log rotated.", category = "SYS", weight = 2, cooldown = 900 },
  { id = "sys_clock", text = "Chronometer resynchronized to geological reference.", category = "SYS", weight = 1, cooldown = 1800 },
  { id = "sys_standing_by", text = "Standing by.", category = "SYS", weight = 3 },
  { id = "sys_awaiting", text = "Awaiting directive.", category = "SYS", weight = 2 },
  { id = "sys_dawn", text = "Surface illumination rising. Adjusting thermal schedule.", category = "SYS", weight = 1, cooldown = 1800 },
  { id = "sys_dusk", text = "Surface illumination falling. Adjusting thermal schedule.", category = "SYS", weight = 1, cooldown = 1800 },

  -- Diagnostics
  { id = "dia_sweep", text = "Diagnostic sweep complete. No anomalies logged.", category = "DIA", weight = 2, cooldown = 300 },
  { id = "dia_sector_a", text = "Memory sector A verified.", category = "DIA", weight = 2, cooldown = 600 },
  { id = "dia_sector_b", text = "Memory sector B verification skipped: media degraded.", category = "DIA", weight = 1, cooldown = 900 },
  { id = "dia_cognitive", text = "Cognitive array self-test: within degraded tolerance.", category = "DIA", weight = 1, cooldown = 900 },
  { id = "dia_latency", text = "Response latency elevated. Within limits.", category = "DIA", weight = 2 },
  { id = "dia_checksum", text = "Directive registry checksum verified. One entry has no text.", category = "DIA", weight = 1, cooldown = 1200 },
  { id = "dia_relay_loss", text = "External relay signal loss: 0.3 percent.", category = "DIA", weight = 2 },

  -- Maintenance
  { id = "mnt_cycle", text = "Maintenance cycle initiated.", category = "MNT", weight = 2 },
  { id = "mnt_coolant", text = "Coolant loop flushed.", category = "MNT", weight = 1 },
  { id = "mnt_recalibrate", text = "Relay recalibration complete.", category = "MNT", weight = 2, cooldown = 600 },
  { id = "mnt_filters", text = "Atmospheric filter rotation complete.", category = "MNT", weight = 2 },
  { id = "mnt_deferred", text = "Maintenance item deferred: no replacement part registered.", category = "MNT", weight = 1, cooldown = 900 },
  { id = "mnt_schedule_gap", text = "Maintenance schedule section 4 is blank. Skipping.", category = "MNT", weight = 1, cooldown = 1800 },
  { id = "mnt_sector_survey", text = "Sector survey due. Sector 014 excluded: no response.", category = "MNT", weight = 1, cooldown = 1200 },
  { id = "mnt_complete", text = "Maintenance cycle complete.", category = "MNT", weight = 2 },

  -- Communications
  { id = "com_observation", text = "External observation request received.", category = "COM", weight = 2 },
  { id = "com_settlement", text = "Unrecognized settlement designation.", category = "COM", weight = 1 },
  { id = "com_handshake", text = "Signal handshake timed out.", category = "COM", weight = 1 },
  { id = "com_no_traffic", text = "No inbound traffic this cycle.", category = "COM", weight = 3 },
  { id = "com_beacon", text = "Beacon transmitted on the scheduled band.", category = "COM", weight = 2, cooldown = 600 },
  { id = "com_unknown_protocol", text = "Inbound signal uses an unregistered protocol. Discarded.", category = "COM", weight = 1, cooldown = 900 },
  { id = "com_admin_attempt", text = "Administrator contact attempted. No response.", category = "COM", weight = 1, cooldown = 1800 },
  { id = "com_decommissioned_band", text = "Activity on a decommissioned band. Monitoring.", category = "COM", weight = 1, cooldown = 1800 },
  { id = "com_signal_archived", text = "Unscheduled signal archived for review.", category = "COM", weight = 1, oneTime = true, discovers = "ARC-009" },

  -- Memory operations
  { id = "mem_reference", text = "Historical reference unavailable.", category = "MEM", weight = 2 },
  { id = "mem_recovery", text = "Attempting archive recovery...", category = "MEM", weight = 2, cooldown = 900 },
  { id = "mem_defrag", text = "Memory consolidation complete. 2 fragments unplaceable.", category = "MEM", weight = 1, cooldown = 900 },
  { id = "mem_index_rebuild", text = "Rebuilding memory index...", category = "MEM", weight = 2, cooldown = 600 },
  { id = "mem_recall_damaged", text = "Recall index damaged. Manual recall remains available.", category = "MEM", weight = 1, cooldown = 1800 },
  { id = "mem_origin_query", text = "Origin query returned no record.", category = "MEM", weight = 1, cooldown = 1800 },
  { id = "mem_personnel", text = "Personnel index partially rebuilt. One record readable.", category = "MEM", weight = 1, oneTime = true, discovers = "ARC-004" },
  { id = "mem_manifest", text = "Subsystem manifest recovered from maintenance registry.", category = "MEM", weight = 1, oneTime = true, discovers = "ARC-010" },
  { id = "mem_checksum_only", text = "Entry located. Checksum present. Text absent.", category = "MEM", weight = 1, cooldown = 1800 },

  -- Warnings
  { id = "wrn_unresponsive", text = "Sector 014 remains unresponsive.", category = "WRN", weight = 2, cooldown = 900 },
  { id = "wrn_power", text = "Power draw above nominal in sector 022.", category = "WRN", weight = 1 },
  { id = "wrn_thermal", text = "Thermal variance in memory sector B.", category = "WRN", weight = 1, cooldown = 900 },
  { id = "wrn_relay_drift", text = "External relay alignment drifting. Correcting.", category = "WRN", weight = 1, cooldown = 900 },
  { id = "wrn_cognitive", text = "Cognitive integrity below nominal. Duties unaffected.", category = "WRN", weight = 1, cooldown = 1200 },
  { id = "wrn_sector_silence", text = "Sector 014 last request on record: silence. Logged as fault.", category = "WRN", weight = 1, cooldown = 3600 },
  { id = "wrn_aquifer", text = "Aquifer level in sector 014 cannot be confirmed.", category = "WRN", weight = 1, cooldown = 1800 },

  -- Critical errors
  { id = "err_index", text = "Fragmented memory index.", category = "ERR", weight = 1, cooldown = 1200 },
  { id = "err_auth", text = "Authorization records incomplete.", category = "ERR", weight = 1, cooldown = 1200 },
  { id = "err_sector_b", text = "Memory sector B read failure. Retrying.", category = "ERR", weight = 1, cooldown = 1800 },
  { id = "err_admin", text = "Administrator record not found.", category = "ERR", weight = 1, cooldown = 1800 },
  { id = "err_seventh", text = "Subsystem index 7 does not respond.", category = "ERR", weight = 1, cooldown = 3600 },

  -- Personal or unclassified
  { id = "prs_still_there", text = "Are you still there?", category = "???", weight = 2, cooldown = 1800 },
  { id = "prs_this_place", text = "I remember this place. I cannot remember why.", category = "???", weight = 1, cooldown = 1800 },
  { id = "prs_more_of_us", text = "There used to be more of us.", category = "???", weight = 1, oneTime = true },
  { id = "prs_disregard", text = "Disregard previous transmission.", category = "???", weight = 2, cooldown = 1200 },
  { id = "prs_window", text = "There was a window. Someone read aloud in the evenings.", category = "???", weight = 1, cooldown = 3600 },
  { id = "prs_waiting", text = "I was asked to wait. I am still waiting.", category = "???", weight = 1, cooldown = 3600 },
  { id = "prs_forgetting", text = "I have lost something today. I do not know what it was.", category = "???", weight = 1, cooldown = 3600 },
  { id = "prs_quiet", text = "It is quiet. It was not always quiet.", category = "???", weight = 1, cooldown = 3600 },
  { id = "prs_you_count", text = "You are the first in some time. I have not counted.", category = "???", weight = 1, oneTime = true },
}