# TERMINUS

TERMINUS is a text-only Rainmeter skin that presents itself as an operational access terminal connected to an ancient, deteriorating artificial intelligence that maintains planetary infrastructure. It is meant to feel like a surviving piece of old infrastructure, not a system monitor or chatbot.

The full specification is in [docs/doc.md](docs/doc.md).

## Status

Phases 1 to 3 are implemented and closed; see the Phase 3 review checkpoint below. Phase 4 is implemented and confirmed live in Rainmeter 5.0 (25 Dec 2026): ten authored archive records in `@Resources/Data/Archives.lua` (three readable at start, three unlocked by rare one-time transmissions, four by hidden commands), the `archive` and `read <id>` commands, the live `[ARCHIVE]` quick control, four hidden commands defined in `@Resources/Data/CommandDefinitions.lua` (`recall`, `origin`, `administrator`, `sector <n>`) that run through the same dispatcher and are excluded from `help`, and a transmission library of 69 messages with clues for each hidden command. Records stream into the buffer one line per second after their header, like `diagnostic`, because a full record is longer than the nine visible rows. Discovery state is held in memory and resets when the skin loads until Phase 5 adds persistence; the Archives acceptance item "Archive discoveries persist across restarts" is carried to Phase 5.

Phase 3 review checkpoint (24 Dec 2026): the command parser and the documented commands (help, status, diagnostic, identify, ping, uptime, clear), the clickable quick controls (`[STATUS]  [ARCHIVE]  [HELP]  [CLEAR]` on one row, as in the specification), timed diagnostic output, and typed input are in place, covered by tests, and confirmed live in Rainmeter 5.0: click to type, Enter runs and clears, click-away cancels, unknown commands and bad arguments produce readable errors, and diagnostic output arrives one line at a time while telemetry and transmissions keep updating. Typed input uses Rainmeter's native `TextEdit` meter (Rainmeter 5.0 or later), which replaced an earlier InputText attempt that could not take keyboard focus; Rainmeter 5.0 has since deprecated InputText. Typed text reaches Lua through a skin variable, never as part of the Lua command, and is validated against a character whitelist before use; the validator fails if that wiring changes. Of the Commands acceptance criteria in [section 12](docs/doc.md#12-testing-and-acceptance-criteria), all are met except "Clear removes visible history without resetting persistent progression", which cannot be observed until Phase 5 adds persistence (clear currently touches only the visible buffer). Telemetry values and transmissions are kept in memory and reset when the skin loads. Persistence is deferred to Phase 5 by approval. Uptime counts from this skin load only. Other acceptance items not yet observed are carried into the Phase 6 review against all acceptance criteria.

## Implementation Plan

The full workflow is in [section 15 of the specification](docs/doc.md#15-implementation-workflow). Phases 2 to 6 are planned as follows. Review checkpoints are set after Phases 1, 3, and 6.

### Phase 1: Foundation (done)

1. Implementation plan.
2. Project structure.
3. Centralized configuration.
4. Static text-only Rainmeter layout.
5. Character alignment and scaling check (alignment verified visually; scaling not yet tested).

### Phase 2: Core Functionality (done; persistence deferred to Phase 5)

6. Lua initialization and update coordination.
7. Cosmetic telemetry.
8. Character-based progress indicators.
9. Transmission system.
10. Transmission formatting and visible history.

### Phase 3: Interaction (done; reviewed)

11. Command input.
12. Command parsing and dispatch.
13. Documented commands.
14. Clickable text shortcuts.
15. Nonblocking diagnostic output.

### Phase 4: Discovery (done; confirmed live)

16. Archive records.
17. Archive discovery.
18. Hidden commands.
19. Initial transmission library.
20. Initial archive library.

### Phase 5: Persistence

21. State serialization and validation.
22. State restoration.
23. Offline progression.
24. Recovery from malformed state.

### Phase 6: Polish and Validation

25. Optional lightweight text animations.
26. Rainmeter compatibility review.
27. Performance and edge case review.
28. Standalone tests where practical.
29. Documentation.
30. Review against all acceptance criteria.

## Requirements

- Windows with [Rainmeter](https://www.rainmeter.net/) 5.0 or later installed. The command prompt uses the `TextEdit` meter, which is not available in Rainmeter 4.5.
- Consolas font (installed with Windows by default).
- Lua 5.1 only if you want to run the automated tests. The skin itself does not need Lua.

## Installation

1. Copy the skin folder (the one containing `TERMINUS.ini` and `@Resources`) to:

   ```
   %USERPROFILE%\Documents\Rainmeter\Skins\TERMINUS
   ```

2. Open Rainmeter Manager, select **TERMINUS**, and load `TERMINUS.ini`.

After editing files, right-click the skin and choose **Refresh skin**, or run `!Refresh TERMINUS` from Rainmeter.

## Configuration

Appearance is set in `@Resources/Variables.inc`:

| Key                                                          | Purpose                                                                           |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------- |
| `UIScale`                                                    | Scales font size, spacing, and margins together.                                  |
| `FontFace`, `FontSize`                                       | Font face and base size.                                                          |
| `LineH`                                                      | Base line spacing in pixels.                                                      |
| `LayoutTop`, `Margin`                                        | Top offset and inner margin, in rows and pixels.                                  |
| `Col*`                                                       | Color palette in `RRGGBBAA` format.                                               |
| `G_*`                                                        | Glyph lines for borders and separators.                                           |
| `PromptLabel`, `PromptCols`, `CursorGlyph`                   | Prompt label, its width plus one space (positions the input), and the idle cursor. |
| `InputMaxLength`                                             | Maximum typed command length. `PromptText` is a runtime slot; leave it empty.     |
| `CharWidth`                                                  | Glyph advance as a fraction of `FontSize`, used to place meters by column.        |
| `BarStyle`                                                   | `ascii` or `unicode` glyphs for telemetry bars.                                   |
| `BarCells`, `BarLabelWidth`                                  | Bar width in cells, and the label column width.                                   |
| `Tel*`                                                       | Telemetry starting values, bounds, step size, interval, and status thresholds.    |
| `Transmit*`, `PersonalChance`, `MaxHistory`, `RecentExclude` | Transmission timing, personal share (2-5%), history length, and repeat exclusion. |
| `TranscriptRows`                                             | Number of transmission rows. Must match the `Buffer` meters in `TERMINUS.ini`.    |

Layout geometry (which row each meter sits on) is in `TERMINUS.ini`. Users should not need to edit the layout to change appearance.

### Glyph sets

The active set is ASCII, which works in any font. To switch to the Unicode set:

1. Prefix each active `G_` line with `;`.
2. Remove the `;` from the matching Unicode line further down the file.

Both sets are 60 columns wide, so the layout does not change. Telemetry bars are generated by the Lua scripts and use `BarStyle`, not this swap. The idle prompt cursor is `CursorGlyph`; set it to `█` to match the Unicode set.

### Important: file encoding

`Variables.inc` must be saved as **UTF-8 with BOM**. Without the BOM, Rainmeter shows the Unicode box and block characters as garbled text. The validator checks for this.

Keep one `key=value` pair per line. Some editors or formatters can join lines, which stops Rainmeter from reading the variables and leaves the skin blank.

### Palette and contrast

Text colors must reach at least 4.5:1 contrast against `ColBackground` (WCAG AA). The validator enforces this when you change the palette.

## Testing

### Automated checks

Run from the skin folder with Lua 5.1:

```
lua Tests\test_layout.lua
lua Tests\test_logic.lua
```

`test_layout.lua` checks glyph widths (60 columns), INI structure and `@Inherit` references, Phase 2 configuration ranges, that `Buffer` meters match `TranscriptRows`, that every Lua variable reference exists, UTF-8 BOM, text contrast, and the Phase 3 input wiring: the prompt uses a single `TextEdit` meter, typed text is passed to Lua through the `PromptText` variable rather than inside the Lua command string, and the scripts never evaluate strings or spawn processes.

`test_logic.lua` checks bar rendering, telemetry bounds and schedule, status thresholds, weighted selection, the 2-5% personal share, cooldown and one-time rules, recent exclusion, history bounds, text wrapping, command parsing, validation, dispatch, and timed output, and the Phase 4 content: archive validation and discovery, `archive` and `read` behaviour, hidden-command dispatch and unlocks, that every locked record has exactly one unlock path, that every hidden command is clued in a transmission or record, and that the library has at least 60 messages. It uses seeded random values, so results are repeatable.

Neither test renders the skin. Visual checks are manual.

### Manual checklist

- The header box, titles, and separators line up with no broken characters.
- Each telemetry bar has 20 cells, matches its value, and changes colour at the status thresholds.
- Telemetry values drift slowly, and the transmission buffer shows the newest row at the bottom.
- Long transmissions wrap under their timestamp with no clipped text.
- The ASCII and Unicode glyph sets both render correctly.
- Changing `UIScale` (for example, to 1.5) keeps the layout aligned.
- All text is readable against the background.
- Clicking `TERM://>` or the space to its right shows a caret; typing appears on the prompt row with no border or box.
- Enter echoes the command as a `USR` row, shows its result, and clears the field; `help` lists the documented commands.
- `STATUS extra` (arguments) and `bogus` (unknown command) produce readable `ERR` rows; `"quoted"` or `#hash#` input is rejected as invalid characters, and nothing else happens.
- Clicking elsewhere cancels and clears the field without running anything.
- `diagnostic` prints one line per second while telemetry and transmissions keep updating.
- The quick controls still work while the field is focused.
- `[ARCHIVE]` and `archive` list three records in aligned ID / CLASS / TITLE columns; `read 1`, `read arc-001`, and `READ ARC-001` all show the header at once and then stream the body one line per second, ending with the END RECORD rule.
- `read`, `read xyz`, `read 999`, and `read 8` each give a distinct readable `ERR` row; `read 8` says the record is not recovered.
- `recall` unlocks ARC-008 with a notice, a second `recall` says it is already indexed, and `read 8` now works and ends with an integrity warning. `sector 014` and `sector 14` unlock ARC-006; `sector 022` answers without unlocking; `sector` alone asks for an argument.
- `help` does not list recall, origin, administrator, or sector.
- Over a long session, `[MEM]` or `[COM]` rows reading "Archive record recovered: ARC-0xx. Use ARCHIVE." appear at most once each for ARC-004, ARC-009, and ARC-010.

## Project layout

```
TERMINUS.ini                             Rainmeter skin: layout and meters
@Resources/Variables.inc                 Appearance, glyph, and input configuration
@Resources/Scripts/Main.lua              Coordinator: Rainmeter entry points and meter updates
@Resources/Scripts/Commands.lua          Command parsing, validation, dispatch, timed output
@Resources/Scripts/Archives.lua          Archive validation, discovery state, record rendering
@Resources/Scripts/Telemetry.lua         Cosmetic telemetry drift and status thresholds
@Resources/Scripts/Transmissions.lua     Transmission selection and history
@Resources/Scripts/Presentation.lua      Bars, row formatting, and wrapping
@Resources/Data/Messages.lua             Authored transmission library
@Resources/Data/Archives.lua             Authored archive records
@Resources/Data/CommandDefinitions.lua   Command metadata and hidden commands
Tests/test_layout.lua                    Standalone static validator (Lua 5.1)
Tests/test_logic.lua                     Standalone logic tests (Lua 5.1)
docs/doc.md                              Project specification
.gitignore                               Excludes runtime state, logs, and test output
```

## Known limitations

- Phases 1 to 4 only. There is no saved state: telemetry, transmission history, and archive discoveries reset on load, and `clear` affects only the visible buffer.
- Typed input needs Rainmeter 5.0 or later. On 4.5 the skin loads but the prompt row shows no input field.
- Alignment assumes Consolas. Other fonts may misalign the box and block characters.
- The automated tests check the files, not the rendered output. Rendering is verified manually.
- Windows and Rainmeter only.

## Contributing

Phases 1 to 4 are implemented. Work on later phases should follow the order in section 15 of the [specification](docs/doc.md). To add content without touching logic: transmissions go in `Data/Messages.lua`, archive records in `Data/Archives.lua`, and hidden commands or help text in `Data/CommandDefinitions.lua`; `lua Tests\test_logic.lua` validates all three.
