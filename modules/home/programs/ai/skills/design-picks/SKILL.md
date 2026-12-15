---
name: design-picks
description: Turn a visual or design decision into a self-contained HTML picks page with live previews in the subject's own colours, then record the picked options before implementing. Use for a UI, HUD, menu, layout, theme, icon, animation, texture, in-game effect, desktop look, or an implementation trade-off that is easier to judge side by side. Also use when the user says picks page, artifact, mock it up, show me options, or asks for a design choice in a mod, app or config.
argument-hint: what is being decided, plus any options or earlier picks already known
---

# Design picks page

The page is the decision. The user clicks the mockups, copies one line, and you
implement exactly that. A prose question is not a substitute.

## Before you start

1. Read the project's `AGENTS.md` and the code that owns the screen or effect.
2. Read the latest picks page in the project's `design/` folder if it has one;
   reuse its content and palette, but start from `TEMPLATE.html`'s current
   layout and chrome.
3. Find the subject's own palette and scale:
   - NixOS, DMS, Omni Settings: the matugen colours and the real widget size.
   - A Minecraft mod: its `Theme`/config colours, GUI scale and item icons.
   - Any other app: the colours, fonts and spacing the app already uses.
4. Write 2-4 questions. Each needs 2-4 realistic options, a recommended option,
   and a one-line trade-off per option. Add extras as checkboxes only when they
   can be combined. Per-question note fields come for free from the template;
   do not add a question whose answer is obvious.
5. If the user already asked for something, make it the default and mark it
   "your idea". Do not ask the same question again.

## Build the page

Copy `TEMPLATE.html` beside this file, then replace three blocks in the `<script>`:

1. `CONFIG`: project/kicker, title, lede, stage tabs and captions, questions
   (id, title, desc, options with value, label, `rec`, `your idea`, trade-off
   and `mini` key), extras with defaults, and `fixed` notes list.
2. `MINI`: the SVG mockup for each option's `mini` key.
3. `stageA()` and `stageB()` (plus the sample stage actions and Replay) with
   the real UI at real proportions, 480 x 340 design pixels. Replace the
   `--subject-*` variables with the subject's palette and keep the sample stage
   CSS out of the real styles.

Keep the template's layout and behaviour:

- The **preview stays above the question**: stage tabs (`Stage A` / `Stage B`)
  and the answered count sit above it, followed by question jump chips.
- **One question at a time** below the preview with Prev/Next, dots and note
  field; picking an option redraws the active stage immediately and stays on
  the question. Extras are the final step. The template sizes the stage so it
  fits a laptop viewport with the question.
- **Floating stage toolbar** top-right (`1:1`, `Replay`, `Reset`) with the
  caption below; stage Replay and Reset act on the active stage only.
- **Summary chips** with labels and notes above the sticky **Copy picks** bar;
  fixed notes are a list below the picker; the **Compact** density toggle sits
  in the header and persists.
- `localStorage`, Reset, keyboard focus and reduced-motion handling. The
  copied line is one line, for example:

`Q1A Q2A Q3B | notes: Q1: ... | extras: keys, pause`

Notes appear only when filled; extras are `none` when none are ticked. The page
must be self-contained: no build step, no server, no network. Use system fonts.
Draw the preview with HTML/CSS/SVG; if the project has item textures, use them
as data URIs or simple labelled blocks in the subject's palette. Interactive
previews hold clickable state inside the stage; keep that state separate from
the picks so Reset and Replay stay predictable.

## Save and open

- Project has `design/`: `design/round<N>-<topic>-picks.html`, the next free
  round number. Projects outside this repo keep their own `design/` folder.
- No `design/`: `/tmp/opencode/picks/<project>-round<N>.html`. Do not put the
  page inside the repo to preview it, and do not commit it unless the user asks.
- The in-app browser only opens files inside the opencode workspace. A project's
  `design/` folder outside it, or `/tmp/opencode/picks`, is not a workspace file.
  A `design/` page inside the workspace opens directly with
  `browser.tabs.open({path})`. For `/tmp` or an outside project, serve the folder
  on localhost and open the URL:
  `python3 -m http.server <port> --bind 127.0.0.1 --directory <folder>`, then
  `browser.tabs.open({url: "http://127.0.0.1:<port>/<file>"})`.
- Load the `browser` skill before the first browser call. Stop the local server
  once the picks are in. If the browser tool is unavailable, print the absolute
  path and ask the user to open it.
- Keep the page open while the user picks. When they paste the line, read it
  back before implementing.

## After the picks

1. Record the one-line picks (including any notes) in the project's design note
   or the current `docs/todo/` file. For a mod, that is the round note under its
   `design/` folder; for a NixOS screen, the plan or todo that asked for it.
2. Implement exactly the picked options. If one answer is still ambiguous, ask
   one focused question; do not invent the missing choice.
3. Run the app or game, or screenshot the result, and compare it with the page.
   A build that compiles is not a visual check.
4. A later round is a new file (or an update with the round bumped). Keep the
   earlier picks as defaults and add only the new questions.

## Quality checklist

- The page answers the questions without a paragraph of prose.
- The preview never scrolls out of view: tabs, answered count, jump chips and
  preview above, one question at a time below, and the workspace fits a laptop
  screen.
- Two live stages, real palette, real scale, real labels and counts; tabs switch
  them and the floating toolbar's 1:1, Replay and Reset work.
- Every option has a mini mockup; clicking it updates the active stage
  immediately.
- The recommended option is first and says REC; earlier picks are the defaults
  and say "your idea".
- Extras are checkboxes (last step); fixed notes are a list, not questions.
- Each question has a note field; notes survive question switches and reload,
  show in the summary chips and appear in the copied line.
- Copy picks works (including the embedded-browser fallback), the state
  survives reload, Compact density persists, Reset restores defaults, notes,
  first question, stage A and comfortable density.
- Responsive, keyboard-accessible (native radios/checkboxes, arrow-key tabs,
  focus rings), reduced motion respected, no console errors.
- No lorem ipsum, no random art, no placeholder colours.

## Do not

- Use a picks page for a decision with one obvious answer.
- Ask a visual question in prose and skip the page.
- Implement before the picks.
- Ship a page that needs a build or network.
- Let the preview show a different state from the selected radio.
- Put the questions and preview on one long page where you must scroll between
  them; the preview stays on screen while picking.

## Examples

- `~/Projects/omnicrafter-modern/design/round1-layout-picks.html` to
  `round10-folded-picks.html`.
- `~/Projects/omnicrafter/design/omni-crafter-picks.html`,
  `plans-picks.html` and `plans-views-picks.html`.

Read one before building. Copy the interaction, not the content.
