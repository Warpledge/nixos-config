# GTO 0.6.0 Quests

0.6's quest chapters are written in code, in GTOCore's
`data/quest/chapter/New*Chapter.java`, and cover Steam through MAX (checked 2026-11-07).
The world keeps quest progress in `data/gtocore_quests.dat`, beside FTB Quests' own data.

For comparison, 0.5.6's book was complete through UHV, had 49 quests in UEV, and left UIV,
UXV and OpV as empty placeholders.

Quest text in the dev builds can be machine-translated from Chinese.

**New GTO Quest Book (Dev 34, testing).** GTOCore also ships its own `GTO Quest Book`
(`gtocore:quest_book`, sidebar button, keybind unbound by default) whose chapters are
the code-defined ones above. It is mostly Chinese because translations fall back to the
source text. Its progress and rewards are separate from FTB Quests, so using both books
can pay the same quest twice. The sidebar button is disabled in
`config/sidebar_buttons.json`, which `gto carry` copies, leaving only the FTB book
reachable.

**Dev 34 FTB fixes.** The shipped FTB chapters referenced removed or moved items:
`gtmthings:advanced_terminal` in `main-stoneage.snbt` (now `gtceu:terminal`),
`gtmthings:wireless_energy_binding_tool` in `wireless-energy.snbt` (now
`gtmthings:wireless_energy_terminal`), and `ars_nouveau:ritual_flight` in `magic1.snbt`
and `tips.snbt` (removed from Ars Nouveau; those tasks were removed). The instance's
`config/ftbquests` files are patched; a fresh pack build needs the same edits until GTO
fixes them upstream. Dev 36 still has the same references, so the edits were reapplied
to the fresh Dev 36 instance on 2026-12-20.
