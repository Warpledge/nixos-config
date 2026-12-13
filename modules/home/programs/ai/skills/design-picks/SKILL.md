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
2. Read the latest picks page in the project's `design/` folder if it has one.
   `~/Projects/omnicrafter-modern/design/round10-folded-picks.html` is the
   current model for the chrome, questions, live stages and Copy picks bar.
3. Find the subject's own palette and scale:
   - NixOS, DMS, Omni Settings: the matugen colours and the real widget size.
   - A Minecraft mod: its `Theme`/config colours, GUI scale and item icons.
   - Any other app: the colours, fonts and spacing the app already uses.
4. Write 2-4 questions. Each needs 2-4 realistic options, a recommended option,
   and a one-line trade-off per option. Add extras as checkboxes only when they
   can be combined.
5. If the user already asked for something, make it the default and mark it
   "your idea". Do not ask the same question again.

## Build the page

Copy `TEMPLATE.html` beside this file, then replace:

- the header, lede and stage captions;
- the `--subject-*` variables with the subject's palette;
- the questions, options, mini mockups and extras;
- `stageA()` and `stageB()` with the real UI at real proportions.

Keep the sticky **Copy picks** bar, `localStorage`, Reset, keyboard focus and
reduced-motion handling. The output is one line, for example:

`Q1A Q2A Q3B | extras: keys, pause`

The page must be self-contained: no build step, no server, no network. Use system
fonts. Draw the preview with HTML/CSS/SVG; if the project has item textures, use
them as data URIs or simple labelled blocks in the subject's palette.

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

1. Record the one-line picks in the project's design note or the current
   `docs/todo/` file. For a mod, that is the round note under its `design/`
   folder; for a NixOS screen, the plan or todo that asked for it.
2. Implement exactly the picked options. If one answer is still ambiguous, ask
   one focused question; do not invent the missing choice.
3. Run the app or game, or screenshot the result, and compare it with the page.
   A build that compiles is not a visual check.
4. A later round is a new file (or an update with the round bumped). Keep the
   earlier picks as defaults and add only the new questions.

## Quality checklist

- The page answers the questions without a paragraph of prose.
- Two live stages, real palette, real scale, real labels and counts.
- Every option has a mini mockup; clicking it updates the stage immediately.
- The recommended option is first and says REC.
- Earlier picks are the defaults; extras are checkboxes; fixed notes are not
  questions.
- Copy picks works, the state survives reload, Reset restores the defaults.
- Responsive, keyboard-accessible, reduced motion respected.
- No lorem ipsum, no random art, no placeholder colours.

## Do not

- Use a picks page for a decision with one obvious answer.
- Ask a visual question in prose and skip the page.
- Implement before the picks.
- Ship a page that needs a build or network.
- Let the preview show a different state from the selected radio.

## Examples

- `~/Projects/omnicrafter-modern/design/round1-layout-picks.html` to
  `round10-folded-picks.html`.
- `~/Projects/omnicrafter/design/omni-crafter-picks.html`,
  `plans-picks.html` and `plans-views-picks.html`.

Read one before building. Copy the interaction, not the content.
