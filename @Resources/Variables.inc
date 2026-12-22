; TERMINUS configuration. Edit appearance and glyph values here.
; Layout geometry (positions and row order) lives in TERMINUS.ini.
;
; Glyph set: the active G_ lines are ASCII. For the Unicode set, prefix each
; active G_ line with ; and remove the ; from its Unicode alternative further below.
[Variables]
UIScale=1.0
FontFace=Consolas
FontSize=10
LineH=16
LayoutTop=5
Margin=5

; Palette (RRGGBBAA). Text colors are chosen for at least 4.5:1 contrast against
; ColBackground (WCAG AA); the validator enforces this.
ColBackground=111310FF
ColPrimary=E8DDB4FF
ColSecondary=C9D1B8FF
ColMuted=A3AB96FF
ColSeparator=7C8270FF
ColWarning=E0A07AFF
ColCritical=E5806FFF
ColPersonal=F5EBC4FF

; ASCII glyph set (active). Every composite line is 60 columns wide.
G_BoxTop=+==========================================================+
G_Title=|  T E R M I N U S                                         |
G_Subtitle=|  PLANETARY ADMINISTRATION INTERFACE                      |
G_BoxBottom=+==========================================================+
G_SepIntegrity=---[ SYSTEM INTEGRITY ]-------------------------------------
G_SepBuffer=---[ TRANSMISSION BUFFER ]----------------------------------
G_SepRule=------------------------------------------------------------
G_BarCog=COGNITION    [############........] 62%
G_BarMem=MEMORY       [#####...............] 24%
G_BarStr=STRUCTURE    [################....] 79%
G_BarCom=COMMS        [##################..] 91%
G_Prompt=TERM://> _

; Unicode glyph set (inactive). Same widths as the ASCII set.
;G_BoxTop=╔══════════════════════════════════════════════════════════╗
;G_Title=║  T E R M I N U S                                         ║
;G_Subtitle=║  PLANETARY ADMINISTRATION INTERFACE                      ║
;G_BoxBottom=╚══════════════════════════════════════════════════════════╝
;G_SepIntegrity=───[ SYSTEM INTEGRITY ]─────────────────────────────────────
;G_SepBuffer=───[ TRANSMISSION BUFFER ]──────────────────────────────────
;G_SepRule=────────────────────────────────────────────────────────────
;G_BarCog=COGNITION    [████████████░░░░░░░░] 62%
;G_BarMem=MEMORY       [█████░░░░░░░░░░░░░░░] 24%
;G_BarStr=STRUCTURE    [████████████████░░░░] 79%
;G_BarCom=COMMS        [██████████████████░░] 91%
;G_Prompt=TERM://> █
