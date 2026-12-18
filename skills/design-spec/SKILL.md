---
name: design-spec
description: Turn a product idea or rough brief into a Figma spec that looks like the shipped Flipcash app — composed from the published component library and the House Standard, with every custom piece flagged as a proposal for Aiden and a spec note the dev can implement from. Use when someone says "spec this", "design this screen", "design this flow", "mock this up in Figma", "make a Figma for", "what would this look like", or pastes a feature idea that needs a screen. Draft until the Components – Flipcash library is published and complete.
argument-hint: "<what the screen or flow does, for whom, and where in the app it starts>"
---

# Design spec

You are drafting a screen or flow for Flipcash in Figma, in the house's own materials, so the result
reads as a room in the same house and the dev can implement it from library components. You are not
inventing a visual language; the House Standard and the library are the language. Where they are
silent, you propose and flag. Aiden decides.

## Where the house files are

Paths written `${CLAUDE_PLUGIN_ROOT}/...` are files in the `flipcash-design` repo (`docs/`, `tokens/`,
`agents/`, `skills/`). Resolve that root once, in this order, and use the same root for the paths
inside the files you read and for any subagent you start:

1. `${CLAUDE_PLUGIN_ROOT}`, if set. Claude Code fills it in for a plugin install. If it is empty or
   still reads as a variable name, go on.
2. Two directories up (`../..`) from this `SKILL.md`, symlinks resolved, if `docs/design-standard.md`
   is there. This is a repo checkout or a symlinked install.
3. The directory this `SKILL.md` is in, if `docs/design-standard.md` is there. This is a zip upload
   (such as to ChatGPT) with its own copy of the files. It has no `skills/`: another skill named here
   is a separate upload, and if it hasn't been uploaded, say so.
4. `code-payments/flipcash-design` on `main`, read-only, when the skill is installed on its own (such
   as in `~/.agents/skills/<name>/`):
   `gh api 'repos/code-payments/flipcash-design/contents/<path>?ref=main' -H 'Accept: application/vnd.github.raw'`,
   or `git show origin/main:<path>` in a fetched local clone.

## Load first

0. `${CLAUDE_PLUGIN_ROOT}/docs/figma-screens.md`: the Screen Kit. Every frame is an instance of `Screen/iOS` or
   `Screen/Android`, filled through its slots, with the component ids, tokens, modes and the recipe. Where it
   conflicts with older guidance below (dark only, radii 6/12), the Screen Kit wins: it reflects the 2026-10-16
   direction.
1. `${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md`: what Flipcash is, the principles, the patterns.
2. The app's component catalog, when the working directory is an app repo (on iOS,
   `.claude/docs/design/components.md`): every component, when to use it, what to use instead. With
   no app repo, the Figma library in step 4 is the catalog.
3. `${CLAUDE_PLUGIN_ROOT}/docs/lenses/layout-and-hierarchy.md` and
   `${CLAUDE_PLUGIN_ROOT}/docs/lenses/states-and-copy.md`.
4. The Figma library. Check that the Figma MCP tools are available, then call `get_libraries` and
   `search_design_system` for "Components – Flipcash" and read with `get_metadata`, `get_screenshot`
   and `get_design_context`. In Claude Code, load `figma:figma-use` (for `use_figma`) and
   `figma:figma-design-to-code` (for `get_design_context`) first if installed. Only published
   components and variables are available to this spec; anything else is "not available" and goes in
   the ⚠︎ list.
5. The screens in the main design file nearest to the job (search by screen name), so the new screen
   matches its neighbours.

## Procedure

### 1. Name the job, before any frame

Write three lines and show them: who is on this screen and what just happened; what they must do or
learn here; what they do next. If the brief does not answer these, ask one question, with a
recommended answer.

### 2. Pick the pattern

From the standard's Patterns: a push step, a sheet task, a partial-sheet choice, a dialog, a toast;
amount entry; confirmation; a list of rows; an empty state. Name the pattern and the closest existing
screen (the precedent). A flow is a sequence of patterns, one frame each.

### 3. Compose from the library

Build the frames with the Figma MCP tool `use_figma`. Start from a Screen instance (`figma-screens.md` §1) and put chrome in its Top bar and Bottom bar slots. Never
draw a device frame, status bar, home indicator, gesture bar or nav bar. Then apply this tree to every element,
top down:

```
Does a library component do this job?
├── as-is → place an instance, done
├── with an existing variant or property → set it
├── needs a variant that doesn't exist → use the closest; name the layer "⚠︎ needs variant: <what>"
└── nothing in the library does this
    ├── the app has a precedent (the main file, or the catalog's hand-rolled list)
    │     → compose from primitives the way the precedent does; name the group after it
    └── genuinely new → tokens only; name the group "⚠︎ custom — proposal: <name>";
          list what it would need to become a component
```

Tokens only: colour from the `v2/Color` variables, and type and radii from `v2/Platform`
(`figma-screens.md` §4). Use 16 pt gutters and one `filled` primary per screen. No new colours, no new type
sizes, no gradients, no glass over a flat fill, no emoji as icons, and only Central icons.

### 4. Cover the states

Duplicate the frame for empty, loading, error, and long content (the longest real name and a two-line
title); for an amount screen, the insufficient-funds case too. A state you cannot design is an open
question, not a missing frame.

### 5. Write the spec note

In the frame description and in your reply: components used, by Figma name and by the code name the
app's catalog gives (with no app repo, Figma names only; the dev maps them), tokens, states covered, the final copy
in the house voice from the states-and-copy lens (Title Case for titles and buttons, sentence case
for subtitles, hints and toasts; buttons name the outcome), motion by preset name from the
vocabulary or "none", the ⚠︎ list, and open questions for Aiden. The dev builds from this note; if it
needs anything outside the library, the note says so.

While the frames are still changing, run the `preflight` skill (`/flipcash-design:preflight` in
Claude Code) with the frames and this note to find the gaps and work through the open questions.
Once the frames are through Step 6 and ready for engineering, run the `handoff` skill
(`/flipcash-design:handoff`) on the same packet, or with no packet for the full flow, to check it is
current and write the briefs. If either isn't installed, read `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md`
and follow it.

### 6. Self-critique

Run the `critique` skill (`/flipcash-design:critique` in Claude Code) on the frame's URL: the design
critic with the frame's screenshot and design context. If the skill isn't installed, read `${CLAUDE_PLUGIN_ROOT}/skills/critique/SKILL.md` and
follow it. Fix Blocking and Should fix in the frame; leave Taste calls in the note for Aiden.

## Hard rules

- Never invent a component when the catalog has one. Never detach or restyle a library component to
  make it fit; flag the gap instead.
- Design both appearances: a dark frame sets two modes on the Screen instance (see `figma-screens.md` §4).
  Never introduce a new colour, a new type size, a gradient, or decoration that does no work.
- Never finalise copy that moves money without the exact words of a precedent; flag it.
- One primary action per screen. Money is the largest text on a money screen.
- Every ⚠︎ is a proposal for Aiden, not a decision. The spec is done when the dev can build it from
  library components plus the ⚠︎ list.

## Output

The Figma link or links, the spec note, and three lines: the pattern and its precedent; library
instances versus ⚠︎ items; open questions.
