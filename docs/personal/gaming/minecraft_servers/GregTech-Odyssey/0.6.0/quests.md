# GTO 0.6.0 Quests

0.6's quest chapters are written in code, in GTOCore's
`data/quest/chapter/New*Chapter.java`, and cover Steam through MAX (checked 2026-11-07).
The world keeps quest progress in `data/gtocore_quests.dat`, beside FTB Quests' own data.

For comparison, 0.5.6's book was complete through UHV, had 49 quests in UEV, and left UIV,
UXV and OpV as empty placeholders.

Quest text in the dev builds can be machine-translated from Chinese.

**GTO Quest Book (Dev 36, testing).** GTOCore's `GTO Quest Book` (`gtocore:quest_book`,
sidebar button, keybind unbound by default) uses the code-defined chapters above. The
Dev 36 Open Loader `gto_i18n` pack translates all 5,228 `gtocore.quest.*` strings into
English with no Chinese values left; the book is still labelled testing and points to
FTB Quests as its fallback. Its progress and rewards are separate from FTB Quests, so
use one book rather than both. `config/sidebar_buttons.json` shows the GTO Quest Book
button and hides the FTB Quests button, and `gto carry` copies it. The FTB Quests English
file still has 280 values containing Chinese and four chapter files have raw Chinese
text; keep FTB only as the fallback.

**Dev 34 FTB fixes.** The shipped FTB chapters referenced removed or moved items:
`gtmthings:advanced_terminal` in `main-stoneage.snbt` (now `gtceu:terminal`),
`gtmthings:wireless_energy_binding_tool` in `wireless-energy.snbt` (now
`gtmthings:wireless_energy_terminal`), and `ars_nouveau:ritual_flight` in `magic1.snbt`
and `tips.snbt` (removed from Ars Nouveau; those tasks were removed). The instance's
`config/ftbquests` files are patched; a fresh pack build needs the same edits until GTO
fixes them upstream. Dev 36 still has the same references, so the edits were reapplied
to the fresh Dev 36 instance on 2026-12-20.
