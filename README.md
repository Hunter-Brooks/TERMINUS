# TERMINUS

TERMINUS is a text-only Rainmeter skin that presents itself as an operational access terminal connected to an ancient, deteriorating artificial intelligence that maintains planetary infrastructure. It is meant to feel like a surviving piece of old infrastructure, not a system monitor or chatbot.

The full specification is in [docs/doc.md](docs/doc.md).

## Status

Phase 1 (Foundation) is implemented: a static, text-only layout with placeholder values. Telemetry, transmissions, commands, archives, and persistence are not implemented yet.

## Implementation Plan

The full workflow is in [section 15 of the specification](docs/doc.md#15-implementation-workflow). Phases 2 to 6 are planned as follows. Review checkpoints are set after Phases 1, 3, and 6.

### Phase 1: Foundation (done)

1. Implementation plan.
2. Project structure.
3. Centralized configuration.
4. Static text-only Rainmeter layout.
5. Character alignment and scaling check (alignment verified visually; scaling not yet tested).

### Phase 2: Core Functionality

6. Lua initialization and update coordination.
7. Cosmetic telemetry.
8. Character-based progress indicators.
9. Transmission system.
10. Transmission formatting and visible history.

### Phase 3: Interaction

11. Command input.
12. Command parsing and dispatch.
13. Documented commands.
14. Clickable text shortcuts.
15. Nonblocking diagnostic output.

### Phase 4: Discovery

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

- Windows with [Rainmeter](https://www.rainmeter.net/) installed.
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

| Key | Purpose |
| --- | --- |
| `UIScale` | Scales font size, spacing, and margins together. |
| `FontFace`, `FontSize` | Font face and base size. |
| `LineH` | Base line spacing in pixels. |
| `LayoutTop`, `Margin` | Top offset and inner margin, in rows and pixels. |
| `Col*` | Color palette in `RRGGBBAA` format. |
| `G_*` | Glyph lines for borders, separators, bars, and the prompt. |

Layout geometry (which row each meter sits on) is in `TERMINUS.ini`. Users should not need to edit the layout to change appearance.

### Glyph sets

The active set is ASCII, which works in any font. To switch to the Unicode set:

1. Prefix each active `G_` line with `;`.
2. Remove the `;` from the matching Unicode line further down the file.

Both sets are 60 columns wide, so the layout does not change.

### Important: file encoding

`Variables.inc` must be saved as **UTF-8 with BOM**. Without the BOM, Rainmeter shows the Unicode box and block characters as garbled text. The validator checks for this.

Keep one `key=value` pair per line. Some editors or formatters can join lines, which stops Rainmeter from reading the variables and leaves the skin blank.

### Palette and contrast

Text colors must reach at least 4.5:1 contrast against `ColBackground` (WCAG AA). The validator enforces this when you change the palette.

## Testing

### Automated (static) checks

Run from the skin folder with Lua 5.1:

```
lua Tests\test_layout.lua
```

The validator checks glyph widths (60 columns), telemetry bar cell counts and percentages, INI structure and `@Inherit` references, UTF-8 BOM, and text contrast. It does not render the skin, so visual checks are manual.

### Manual checklist

- The header box, titles, and separators line up with no broken characters.
- Each telemetry bar has 20 cells and matches its percentage.
- The ASCII and Unicode glyph sets both render correctly.
- Changing `UIScale` (for example, to 1.5) keeps the layout aligned.
- All text is readable against the background.

## Project layout

```
TERMINUS.ini              Rainmeter skin: layout and meters
@Resources/Variables.inc  Appearance and glyph configuration
Tests/test_layout.lua     Standalone static validator (Lua 5.1)
docs/doc.md               Project specification
.gitignore                Excludes runtime state, logs, and test output
```

## Known limitations

- Phase 1 only. Telemetry values are static, and there are no commands, transmissions, archives, or saved state.
- Alignment assumes Consolas. Other fonts may misalign the box and block characters.
- The automated tests check the files, not the rendered output. Rendering is verified manually.
- Windows and Rainmeter only.

## Contributing

Phase 1 is committed. Work on later phases should follow the order in section 15 of the [specification](docs/doc.md).
