# TERMINUS — Rainmeter Skin POC

## 1. Project Overview

Build a complete, functional Rainmeter skin named **TERMINUS**.

TERMINUS is an interactive desktop artifact from an original science-fiction/fantasy universe. It represents an operational access terminal connected to an ancient, deteriorating artificial intelligence responsible for maintaining planetary infrastructure.

The civilization that originally constructed this intelligence has disappeared. Modern inhabitants perceive the intelligence as God, and much of its original technology has been forgotten.

The terminal should feel like a surviving piece of ancient infrastructure rather than a modern desktop utility, chatbot, or conventional system monitor.

### Project Roadmap

This project is the first of four planned proofs of concept:

1. **TERMINUS** — Interactive Rainmeter terminal skin.
2. **The Forgotten Language** — A fictional programming language interpreter.
3. **The Visual Language** — A glyph system, fictional vocabulary, and custom rendering.
4. **Integration** — Connect the fictional language interpreter to TERMINUS and simulated planetary infrastructure.

Only implement the first POC. The remaining phases are provided for architectural context.

---

## 2. Development Philosophy

- Prioritize a small, polished, functional experience.
- Keep the implementation self-contained within Rainmeter.
- Use Rainmeter INI configuration, native meters, native measures, Lua scripting, and the native TextEdit meter for typed input where appropriate.
- Do not require Python, Node.js, external services, API keys, an LLM, or a separate running application.
- Separate presentation, application logic, configuration, authored content, and persistent state.
- Favor straightforward, maintainable code over unnecessary abstractions.
- Allow future content expansion without requiring changes to the core engine.
- Do not implement features from later POCs prematurely.
- Treat TERMINUS primarily as a piece of interactive narrative art rather than a productivity tool.

---

## 3. Visual Design

### 3.1 Overall Aesthetic

Combine industrial science-fiction technology with ancient, mysterious machinery.

TERMINUS should resemble an ancient administrative shell designed for technical personnel.

The interface should appear:

- Functional.
- Durable.
- Utilitarian.
- Mysterious.
- Subtly unfamiliar.
- Technologically advanced but aesthetically antiquated.

Draw inspiration from:

- Retro industrial mainframe terminals.
- Monochrome CRT computer interfaces.
- The MU/TH/UR computer from Alien.
- Sophisticated terminal user interfaces (TUIs).
- ASCII and Unicode text art.

The aesthetic must be expressed entirely through typography, spacing, terminology, text formatting, and character-based ornamentation.

Avoid bright cyberpunk neon, modern dashboard aesthetics, overt religious imagery, and excessive visual clutter.

### 3.2 Strict Text-Only Requirement

All visible interface elements must be rendered as text.

Do not use:

- Graphical progress bars.
- Shape-based decorative elements.
- Images or textures.
- Icons.
- Graphical buttons.
- Graphs or charts.
- Dashboard cards.
- Decorative graphical borders.
- Gradients.
- Graphical meters.

A solid background is permitted for readability.

Use Rainmeter String meters for visible content wherever possible.

Nonvisual measures and one TextEdit meter for the command prompt are permitted for functionality. The TextEdit meter renders only text and a caret; it must not draw a focus border or a background that differs from the skin background.

All borders, separators, ornaments, and progress indicators should be constructed using ASCII or Unicode characters.

### 3.3 Dimensions

- Default dimensions: approximately 450 × 600 pixels.
- Treat these dimensions as a target rather than a rigid requirement.
- Adjust dimensions as necessary to maintain consistent character alignment and readable typography.
- Support configurable uniform scaling.
- Maintain consistent spacing.
- Ensure all meters remain within the intended skin boundaries.

### 3.4 Color Palette

Use a centralized, configurable color palette.

Suggested defaults:

| Purpose               | Color   |
| --------------------- | ------- |
| Background            | #111310 |
| Primary text          | #C4B68A |
| Secondary text        | #9CAA8E |
| Muted text            | #777D6D |
| Separators            | #55594D |
| Warning               | #BC805D |
| Critical error        | #B45C50 |
| Personal transmission | #E0D3AB |

Prefer muted amber, olive, aged metal, and dark charcoal tones.

Use color sparingly to distinguish message categories and severity.

The interface should remain understandable in monochrome.

### 3.5 Typography

Use consistent monospaced typography throughout the interface.

Default to Consolas or another readily available Windows monospaced font that supports the necessary Unicode characters.

Expose the following through centralized configuration:

- Font face.
- Font size.
- Character spacing, where supported.
- Line spacing.
- Uniform scale.

Ensure Unicode box-drawing and block characters render at appropriate widths.

Provide an ASCII-only fallback mode for fonts that do not render Unicode characters correctly.

Do not require externally downloaded fonts.

### 3.6 Interface Layout

Arrange the interface vertically:

1. Terminal header.
2. Connection and node metadata.
3. System integrity section.
4. Transmission buffer.
5. Command prompt.
6. Clickable text shortcuts.
7. Terminal footer.

Conceptual example:

```text
╔══════════════════════════════════════╗
║  T E R M I N U S                     ║
║  Planetary Administration Interface  ║
╚══════════════════════════════════════╝

NODE: 071         REVISION: UNKNOWN
LINK: ESTABLISHED  AUTH: UNVERIFIED
UPTIME: 00482D 07H 13M 09S

───[ SYSTEM INTEGRITY ]────────────────

COGNITION    [████████████░░░░░░░░] 62%
MEMORY       [█████░░░░░░░░░░░░░░░] 24%
STRUCTURE    [████████████████░░░░] 79%
COMMS        [██████████████████░░] 91%

───[ TRANSMISSION BUFFER ]─────────────

17:02:11 [SYS] Atmospheric relay online.
17:03:24 [SYS] Polling sector 014...
17:03:26 [WRN] Sector 014 unresponsive.
17:04:02 [MEM] Attempting recovery...
17:04:03 [ERR] Fragmented memory index.
17:06:18 [MNT] Maintenance initiated.
17:08:32 [COM] Unknown signal detected.
17:09:41 [???] Are you still there?
17:10:06 [SYS] Disregard previous message.

──────────────────────────────────────

TERM://> █

[STATUS]  [ARCHIVE]  [HELP]  [CLEAR]

EOF // AWAITING DIRECTIVE
```

This example is conceptual. Adjust character counts, line widths, and spacing to achieve correct alignment.

### 3.7 Header and Metadata

Include:

- TERMINUS title.
- Subtitle: PLANETARY ADMINISTRATION INTERFACE.
- Fictional node identifier.
- Connection status.
- Authorization status.
- Revision identifier.
- Persistent uptime.

Use character-based borders and separators.

Do not create graphical emblems or logos.

### 3.8 Optional Text Effects

Implement only lightweight, configurable text effects:

- Blinking block cursor.
- Subtle typewriter reveal for selected transmissions.
- Occasional authored corrupted characters.
- Brief textual connection-state changes.

Animations must be nonblocking and must not interfere with command input.

Allow all animations to be disabled.

Avoid excessive flickering, screen distortion, or visual noise.

---

## 4. Cosmetic Telemetry

Implement four fictional subsystem metrics.

| Subsystem                | Initial Value |
| ------------------------ | ------------: |
| Cognitive integrity      |           62% |
| Memory coherence         |           24% |
| Infrastructure integrity |           79% |
| Communication integrity  |           91% |

These values are atmospheric and cosmetic.

### Requirements

- Slowly fluctuate within configurable ranges.
- Use small, bounded changes rather than completely random values.
- Update at configurable intervals.
- Persist values across skin reloads and restarts.
- Distinguish healthy, degraded, and critical values through text color.
- Do not read actual PC hardware or operating system metrics.
- Do not connect telemetry to a planetary simulation.
- Do not implement causal relationships between subsystem failures.

### Character-Based Progress Indicators

Generate telemetry bars as strings using filled and unfilled characters.

Default Unicode style:

```text
[████████████░░░░░░░░] 62%
```

ASCII fallback:

```text
[############........] 62%
```

Requirements:

- Default to 20 characters per bar.
- Calculate the number of filled characters from the current percentage.
- Keep total bar length consistent.
- Clamp values between 0 and 100.
- Align labels, bars, and percentages into consistent columns.
- Render bars using String meters.
- Do not use graphical Bar meters.

---

## 5. Transmission System

Create a configurable system that periodically selects authored messages and displays them in the transmission buffer.

Default transmission interval: randomized between 30 and 120 seconds.

The terminal should feel like an active machine performing its duties independently of user interaction.

### 5.1 Message Definitions

Each message definition should support:

- Unique identifier.
- Message text.
- Category.
- Severity.
- Selection weight.
- Optional cooldown.
- Optional one-time-only behavior.
- Optional archive discovery.
- Optional hidden command hint.

### 5.2 Message Categories

| Category                 | Prefix |
| ------------------------ | ------ |
| Routine operations       | [SYS]  |
| Diagnostics              | [DIA]  |
| Maintenance              | [MNT]  |
| Communications           | [COM]  |
| Memory operations        | [MEM]  |
| Warnings                 | [WRN]  |
| Critical errors          | [ERR]  |
| Personal or unclassified | [???]  |
| User-entered commands    | [USR]  |

### 5.3 Personality and Writing Direction

The intelligence should communicate in a mostly mechanical manner, with occasional deeply human moments.

The majority of transmissions should be ordinary operational messages.

Rare personal transmissions should suggest:

- Humanlike consciousness.
- Fragmented memories.
- Loneliness.
- Uncertainty.
- Awareness of cognitive deterioration.
- An incomplete understanding of contemporary humanity.

The intelligence is not constantly distressed or malfunctioning. It remains capable of performing many of its original duties.

Avoid making every transmission mysterious, emotional, or dramatic.

The emotional moments should be meaningful because they contrast with routine machine behavior.

### 5.4 Example Messages

```text
Atmospheric relay synchronized.
Maintenance cycle initiated.
Sector 014 remains unresponsive.
Geological monitoring array operational.
Attempting archive recovery...
ERR: Fragmented memory index.
Authorization records incomplete.
External observation request received.
Primary directive remains unchanged.
Unrecognized settlement designation.
Historical reference unavailable.
Are you still there?
I remember this place. I cannot remember why.
There used to be more of us.
Disregard previous transmission.
```

These examples are illustrative rather than mandatory lore.

### 5.5 Selection Behavior

- Author at least 60 original messages across the categories.
- Use weighted random selection.
- Personal transmissions should constitute approximately 2–5% of ordinary randomized transmissions.
- Make personal transmission frequency configurable.
- Prevent excessive repetition through recent-message tracking or cooldowns.
- Respect one-time-only message flags.
- Do not generate messages using AI at runtime.
- Do not implement causal narrative relationships between messages.

### 5.6 Transmission Buffer

Maintain a bounded transmission history.

Default maximum: 100 entries.

Display the newest messages in a fixed-height terminal output area.

Format transmissions as:

```text
17:02:11 [SYS] Atmospheric relay synchronized.
17:03:24 [WRN] Sector 014 unresponsive.
17:04:03 [ERR] Fragmented memory index.
17:09:41 [???] Are you still there?
```

Requirements:

- Prefix messages with timestamps and category identifiers.
- Apply category-appropriate text colors.
- Wrap long messages cleanly.
- Indent continuation lines appropriately.
- Preserve complete message content in history.
- Prevent text from overflowing the panel.
- Automatically display the newest output.
- Use a fixed pool of String meters or another efficient native text-based approach.

---

## 6. Command Interface

Implement a functional typed command interface using Rainmeter's native TextEdit meter (Rainmeter 5.0 or later) and Lua.

Verify the implementation against supported Rainmeter and TextEdit syntax.

Do not assume Rainmeter provides a conventional editable text field.

Revision note: the original specification named the bundled InputText plugin. Rainmeter 5.0 deprecated InputText in favour of the TextEdit meter, and an InputText prototype could not reliably take keyboard focus in this skin, so TextEdit is the required mechanism.

### 6.1 Command Prompt

Render the prompt as text:

```text
TERM://> █
```

Clicking the prompt should focus the TextEdit meter.

Requirements:

- Accept keyboard input.
- Execute commands on Enter.
- Allow cancellation without executing a command.
- Normalize command names without unnecessarily modifying arguments.
- Handle leading and trailing whitespace.
- Support commands with arguments.
- Display submitted commands in the transmission buffer.
- Display command results in the same buffer.
- Gracefully handle invalid commands and missing arguments.
- Never execute arbitrary operating system commands.
- Never evaluate user input as Lua code.

### 6.2 Documented Commands

#### help

Display available documented commands and short descriptions.

Hidden commands must not appear in the output.

#### status

Display current fictional subsystem integrity values.

Example:

```text
───[ SYSTEM STATUS ]──────────────────

COGNITIVE INTEGRITY ............ 62%
MEMORY COHERENCE ............... 24%
INFRASTRUCTURE INTEGRITY ....... 79%
COMMUNICATION INTEGRITY ........ 91%

STATUS: OPERATIONAL
```

#### diagnostic

Display a short sequence of fictional diagnostic results.

Use nonblocking, update-driven timing rather than blocking execution.

Example:

```text
INITIATING SYSTEM DIAGNOSTIC...

[01] COGNITIVE ARRAY ......... DEGRADED
[02] MEMORY SECTOR A ........ ONLINE
[03] MEMORY SECTOR B ........ CORRUPTED
[04] ATMOSPHERIC CONTROL .... ONLINE
[05] GEOLOGICAL ARRAY ....... ONLINE
[06] DIRECTIVE REGISTRY ..... PARTIAL
[07] EXTERNAL RELAY ......... ONLINE
[08] ORIGIN RECORD .......... NOT FOUND

SCAN COMPLETE.
8 SYSTEMS CHECKED.
4 ANOMALIES DETECTED.

RECOMMENDED ACTION:
Contact original administrator.

ERR: Administrator no longer exists.
```

Diagnostic results are fictional presentation content.

Do not implement a detailed subsystem simulation.

#### identify

Display an incomplete identification response from the intelligence.

Example:

```text
IDENTIFICATION REQUEST RECEIVED

Designation: unavailable.
Primary directive: planetary administration.
Secondary directives: partially corrupted.
Origin record: inaccessible.
```

#### archive

List discovered archive records and their identifiers.

Example:

```text
───[ RECOVERED ARCHIVES ]──────────────

ID       CLASS     TITLE
ARC-001  PUBLIC    Administration
ARC-004  PARTIAL   Personnel Record
ARC-009  UNKNOWN   Untitled Fragment

Use READ <ID> to retrieve a record.
```

#### read <id>

Display the contents of a discovered archive record.

Return an appropriate error when:

- No identifier is supplied.
- The identifier is invalid.
- The record has not been discovered.

Format archive records as terminal documents with appropriate headings, metadata, and body text.

#### ping

Display a fictional connection test result.

Example:

```text
TRANSMITTING HANDSHAKE...
ACKNOWLEDGED.
LINK STABLE.
```

#### uptime

Display elapsed time since the initial activation of the terminal.

Include periods when the skin was closed.

Example:

```text
TERMINAL UPTIME: 00482D 07H 13M 09S
```

#### clear

Clear the visible transmission buffer without resetting:

- Telemetry.
- Discovered archives.
- Initial activation time.
- One-time transmission flags.
- Persistent progression.

### 6.3 Quick Controls

Render frequently used commands as clickable text:

```text
[STATUS]  [ARCHIVE]  [HELP]  [CLEAR]
```

Requirements:

- Use clickable String meters.
- Do not render graphical button backgrounds.
- Optional hover effects should only change text color or emphasis.
- Invoke the same command-handling logic as typed commands.

### 6.4 Command Architecture

Keep the command registry extensible.

A future fictional language interpreter should be able to integrate with the command system without replacing the entire input architecture.

Do not implement that interpreter in this POC.

---

## 7. Archives and Hidden Commands

Create a small collection of fictional archive records that reward exploration.

### 7.1 Archive Definitions

Each archive should support:

- Unique identifier.
- Title.
- Classification.
- Content.
- Initial discovery state.
- Optional discovery condition.

Include at least eight original archive records.

Suggested archive subjects:

- Original planetary administration protocols.
- Incomplete maintenance documentation.
- Fragmented historical records.
- Corrupted personnel records.
- An unidentified human communication.
- Ethical directive documentation.
- A missing subsystem.
- A personal memory fragment.

Some records should be accessible initially.

Others should be discoverable through rare transmissions or hidden commands.

### 7.2 Archive Presentation

Present archive records using terminal-style formatting.

Example:

```text
╔══ ARCHIVE RECORD: ARC-004 ══════════╗

CLASSIFICATION: PARTIAL
ORIGIN: UNKNOWN
INTEGRITY: 38%

───[ BEGIN RECORD ]───────────────────

Personnel designation unavailable.

The original administrators requested
that the system maintain operations
until their return.

No subsequent arrival was recorded.

───[ END RECORD ]─────────────────────

WARNING: Record integrity compromised.
```

Archive content should be fragmentary, ambiguous, and compatible with future worldbuilding.

Avoid establishing major irreversible facts about the fictional universe.

### 7.3 Hidden Commands

Implement at least three hidden commands.

Hidden commands must:

- Be excluded from normal help output.
- Have clues embedded in authored transmissions or archive records.
- Return meaningful fictional responses or unlock records.
- Use the same safe command-dispatch mechanism as documented commands.

Keep archive content and hidden command definitions editable in dedicated content files.

Do not implement:

- A quest system.
- Elaborate puzzle chains.
- A narrative campaign.
- Emergent storylines.
- Complex progression systems.

---

## 8. Persistence and Offline Progression

TERMINUS should appear to continue operating when the skin is closed.

The simulation remains simple and cosmetic. Offline progression exists to preserve the illusion of an independently operating terminal.

### 8.1 Persistent State

Persist:

- Initial activation timestamp.
- Last saved timestamp.
- Current telemetry values.
- Transmission history.
- Discovered archive identifiers.
- One-time transmission flags.
- Relevant message cooldown information.
- Persistent schema version.

### 8.2 Startup Behavior

On startup:

1. Load and validate saved state.
2. Calculate elapsed time since the previous save.
3. Apply bounded cosmetic telemetry changes based on elapsed time.
4. Generate a limited number of fictional historical transmissions representing the offline period.
5. Assign those transmissions timestamps within the elapsed period.
6. Restore archive discovery state.
7. Resume ordinary operation.

Do not generate one event for every missed update during long periods of inactivity.

Use a configurable maximum number of offline transmissions, defaulting to 20.

For long absences, optionally display a summary indicating that older transmissions were omitted from the local buffer.

Example:

```text
LOCAL TERMINAL RECONNECTED.
OFFLINE DURATION: 14H 32M

REMOTE TRANSMISSION BUFFER RECOVERED.
OLDER ENTRIES OMITTED.

RESUMING LIVE OPERATIONS.
```

Offline progression is an approximation.

Do not attempt to reconstruct a complete historical planetary simulation.

### 8.3 Error Handling

Handle:

- First launch with no existing state.
- Missing or malformed state.
- Invalid timestamps.
- System clock moving backward.
- Extended offline periods.
- Skin refreshes.
- Skin unloads.
- Invalid persisted telemetry values.
- Unsupported persistence schema versions.

Save state periodically and during skin unload when supported.

Use a simple, validated data format.

Do not load or execute arbitrary persisted Lua source code.

Use atomic or recoverable writes where practical to reduce the risk of corrupted state.

If persistent state cannot be recovered, initialize safe defaults and display an appropriate fictional system message.

---

## 9. Suggested Architecture

Use a structure similar to:

```text
TERMINUS/
├── TERMINUS.ini
├── @Resources/
│   ├── Variables.inc
│   ├── Styles.inc
│   ├── Scripts/
│   │   ├── Main.lua
│   │   ├── Presentation.lua
│   │   ├── Telemetry.lua
│   │   ├── Transmissions.lua
│   │   ├── Commands.lua
│   │   └── Persistence.lua
│   ├── Data/
│   │   ├── Messages.lua
│   │   ├── Archives.lua
│   │   └── CommandDefinitions.lua
│   └── State/
├── Tests/
├── .gitignore
└── README.md
```

Adapt the structure if necessary for Rainmeter compatibility.

Do not create unnecessary Images or Fonts directories.

### 9.1 TERMINUS.ini

Own the Rainmeter skin definition.

Include:

- Skin metadata.
- Configuration includes.
- Script measures.
- TextEdit meter for the command prompt.
- String meters.
- Clickable text actions.
- Skin lifecycle hooks.
- Update configuration.

Keep application logic out of the INI file where practical.

### 9.2 Main.lua

Coordinate:

- Initialization.
- Update cycles.
- Command dispatch.
- State restoration.
- State saving.
- Subsystem updates.
- Presentation updates.

### 9.3 Presentation.lua

Own:

- Character-based progress indicators.
- Text formatting.
- Column alignment.
- Transmission wrapping.
- Visible buffer formatting.
- Metadata formatting.
- Command output formatting.
- ASCII fallback behavior.
- Presentation-specific animation state.

Keep presentation logic separate from command execution and transmission selection.

### 9.4 Telemetry.lua

Own:

- Cosmetic subsystem values.
- Value bounds.
- Fluctuation rules.
- Update scheduling.
- Status classification.
- Offline telemetry approximation.

### 9.5 Transmissions.lua

Own:

- Weighted message selection.
- Transmission scheduling.
- Cooldowns.
- Recent-message tracking.
- Transmission history.
- One-time message flags.
- Offline message generation.

### 9.6 Commands.lua

Own:

- Command parsing.
- Command dispatch.
- Argument validation.
- Documented command handlers.
- Hidden command handlers.
- Command results.
- Archive discovery interactions.

### 9.7 Persistence.lua

Own:

- State serialization.
- State validation.
- State loading.
- State saving.
- Schema version handling.
- Recovery from malformed state.

### 9.8 Data Files

Contain authored content and configurable definitions.

Messages.lua:

- Transmission definitions.
- Categories.
- Weights.
- Cooldowns.
- Discovery triggers.

Archives.lua:

- Archive definitions.
- Metadata.
- Record content.
- Initial discovery state.

CommandDefinitions.lua:

- Command metadata.
- Help descriptions.
- Hidden command definitions.
- Configurable authored responses.

Ensure Lua modules are loaded using paths compatible with Rainmeter's scripting environment.

Avoid unnecessary global variables.

Keep shared application state explicit.

Exclude generated persistent state and temporary files from version control.

---

## 10. Configuration

Expose user-adjustable settings through a centralized configuration file.

Include:

### Appearance

- Skin scale.
- Font face.
- Font size.
- Line spacing.
- Color palette.
- ASCII fallback mode.
- Telemetry bar character count.
- Filled and unfilled bar characters.
- Optional animation toggles.
- Cursor blink interval.

### Behavior

- Transmission interval minimum.
- Transmission interval maximum.
- Telemetry update interval.
- Telemetry fluctuation bounds.
- Maximum transmission history.
- Maximum offline transmissions.
- Autosave interval.
- Personal transmission frequency.
- Recent-message exclusion count.

### Identity

- Fictional node identifier.
- Terminal subtitle.
- Revision identifier.

Choose sensible defaults so the skin works immediately after installation.

Users should not need to edit Lua application logic to customize ordinary appearance or behavior.

---

## 11. Performance and Compatibility

- Target current Rainmeter versions on Windows (5.0 or later).
- Use supported Rainmeter and Lua features.
- Verify TextEdit meter usage against supported syntax.
- Avoid busy loops.
- Avoid blocking delays.
- Do not spawn external processes.
- Do not make network requests.
- Avoid unnecessary meter redraws.
- Update expensive logic only when necessary.
- Keep memory usage bounded.
- Keep transmission history bounded.
- Ensure the skin remains responsive while idle and during command execution.
- Escape or safely handle authored and user-entered text passed to Rainmeter bangs.
- Prevent command injection through user input or authored content.
- Ensure text animations do not interfere with command entry.
- Ensure Unicode content is stored and rendered using compatible encodings.
- Account for UTF-8 character widths when wrapping or aligning text.
- Use ASCII fallback when Unicode rendering is unreliable.

---

## 12. Testing and Acceptance Criteria

The POC is complete when all applicable acceptance criteria are satisfied.

### Installation and Rendering

- [ ] The skin loads successfully in Rainmeter.
- [ ] The skin requires no external backend, API, or LLM.
- [ ] The interface renders without overlapping elements.
- [ ] Text remains within the intended skin boundaries.
- [ ] Scaling preserves the layout.
- [ ] Monospaced columns align correctly.
- [ ] Unicode box-drawing characters render correctly.
- [ ] ASCII fallback mode works.
- [ ] All visible interface elements are text-based.
- [ ] No graphical progress bars, icons, images, or decorative shapes are used.

### Telemetry

- [ ] All four telemetry values display correctly.
- [ ] Telemetry bars use text characters.
- [ ] Telemetry values fluctuate within configured bounds.
- [ ] Status colors reflect configured thresholds.
- [ ] Telemetry values persist across restarts.

### Transmissions

- [ ] Randomized transmissions appear at configured intervals.
- [ ] Timestamps and category prefixes display correctly.
- [ ] Rare personal transmissions are supported.
- [ ] Message repetition is limited.
- [ ] Long messages wrap correctly.
- [ ] Transmission history remains bounded.
- [ ] New transmissions do not interfere with command input.

### Commands

- [ ] Typed commands execute successfully.
- [ ] Enter submits the command.
- [ ] Quick-control text shortcuts work.
- [ ] Invalid commands produce readable errors.
- [ ] Commands with arguments are parsed correctly.
- [ ] Diagnostic output is nonblocking.
- [ ] Clear removes visible history without resetting persistent progression.
- [ ] Arbitrary user input cannot execute operating system commands or Lua code.

### Archives

- [ ] Initially available archives can be listed and read.
- [ ] Additional archives can be discovered.
- [ ] Undiscovered archives cannot be read prematurely.
- [ ] Hidden commands are functional.
- [ ] Hidden commands are excluded from normal help output.
- [ ] Archive discoveries persist across restarts.

### Persistence

- [ ] State survives a skin refresh.
- [ ] State survives a Rainmeter restart.
- [ ] Offline progression generates a bounded number of historical messages.
- [ ] Offline timestamps are plausible.
- [ ] Long offline periods do not cause performance problems.
- [ ] Missing state does not crash the skin.
- [ ] Malformed state does not crash the skin.
- [ ] Backward system clock changes are handled safely.

### Maintainability

- [ ] Configuration is centralized.
- [ ] Presentation and application logic are separated.
- [ ] Authored content is separated from application logic.
- [ ] New transmissions can be added without modifying core logic.
- [ ] New archive records can be added without modifying core logic.
- [ ] The command registry supports future extension.

Where practical, create standalone Lua tests for:

- Command parsing.
- Telemetry bounds.
- Character-based bar generation.
- Weighted message selection.
- Archive discovery.
- State validation.
- Offline progression.

If Rainmeter is unavailable in the development environment, clearly identify which acceptance criteria require manual testing rather than claiming they have passed.

---

## 13. Documentation

Create a README covering:

- Project concept.
- Installation instructions.
- Loading the skin through Rainmeter Manager.
- Configuration and scaling.
- Font configuration.
- Unicode and ASCII fallback modes.
- Available documented commands.
- How to add transmissions.
- How to create archive records.
- How to define hidden commands.
- Persistent state behavior.
- How to reset persistent state.
- Architecture overview.
- Manual testing checklist.
- Known limitations.

Keep hidden command solutions out of the main user-facing README.

Document their implementation separately if necessary.

---

## 14. Explicitly Out of Scope

Do not implement:

- Real planetary simulation.
- Interconnected subsystem failures.
- Emergent narrative.
- Local or remote LLM integration.
- Actual PC monitoring.
- Real astronomical or weather data.
- Network connectivity.
- Voice interaction.
- Fictional language interpreter.
- Custom glyph language.
- Complex progression or leveling systems.
- Additional applications or services.
- Graphical dashboards.
- Graphical progress bars.
- Images or graphical assets.
- Custom font development.
- Elaborate visual effects.

These features may be considered in later POCs.

Do not introduce architectural complexity solely to accommodate hypothetical future functionality.

---

## 15. Implementation Workflow

First inspect the repository and existing files.

Then proceed in the following order:

### Phase 1 — Foundation

1. Produce a concise implementation plan.
2. Establish the project structure.
3. Create centralized configuration.
4. Implement the static text-only Rainmeter layout.
5. Verify character alignment and scaling.

### Phase 2 — Core Functionality

6. Implement Lua initialization and update coordination.
7. Implement cosmetic telemetry.
8. Implement character-based progress indicators.
9. Implement the transmission system.
10. Implement transmission formatting and visible history.

### Phase 3 — Interaction

11. Implement command input.
12. Implement command parsing and dispatch.
13. Implement documented commands.
14. Implement clickable text shortcuts.
15. Implement nonblocking diagnostic output.

### Phase 4 — Discovery

16. Implement archive records.
17. Implement archive discovery.
18. Implement hidden commands.
19. Author the initial transmission library.
20. Author the initial archive library.

### Phase 5 — Persistence

21. Implement state serialization and validation.
22. Implement state restoration.
23. Implement offline progression.
24. Implement recovery from malformed state.

### Phase 6 — Polish and Validation

25. Implement optional lightweight text animations.
26. Review Rainmeter compatibility.
27. Review performance and edge cases.
28. Add standalone tests where practical.
29. Add documentation.
30. Review the implementation against all acceptance criteria.

Proceed with implementation after planning.

Do not stop after producing a design document.

Make reasonable implementation decisions independently.

Ask for clarification only when a missing requirement materially prevents progress.

Clearly disclose implementation limitations and any requirements that could not be verified.

---

## 16. Final Deliverable

The final deliverable should be a working, installable, self-contained Rainmeter skin.

TERMINUS should feel like a functioning terminal from a forgotten civilization, not a dashboard styled to resemble one.

It should remain interesting when left idle, reward occasional interaction, and provide a subtle window into the fictional universe.

The user should be able to leave TERMINUS running on their desktop, occasionally notice a transmission, investigate an archive, issue a command, and discover something unexpected.

Prioritize:

1. Atmosphere.
2. Reliability.
3. Simplicity.
4. Text-based visual polish.
5. Extensibility.

Do not sacrifice the identity of the project in pursuit of additional functionality.
