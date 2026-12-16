---
name: handoff
description: Turn a Figma design, a design-spec note or a product brief into one version-pinned Engineering Handoff Packet for design and product to review before engineering starts, covering what stays or goes from the shipped app, who sees what, states, copy, feasibility and every open question in one batch. Use when someone says "engineering handoff packet", "handoff packet for this design", "is this design ready for eng", "prep this for engineering", "what will eng ask about this design", or "update the handoff packet". Not for session handoff notes between agents.
argument-hint: "<figma node or url, or design-spec note> [<previous packet to update>]"
---

# Handoff

You are writing the packet engineering builds from: one markdown file that answers the questions a
dev would otherwise stop and ask mid-build, and lists the ones nobody has answered yet. Design and
product review it and fill in the answers before engineering starts. It says what to build and what
is undecided. It has no file paths to edit, no task breakdown and no estimates; those are
engineering's.

## 1. Gather the inputs

- **The frames.** Every node for the flow, including state frames, sheets, menus and notes frames.
  From a URL, take the file key and the `node-id`, with its `-` turned into `:`. Load
  `figma:figma-design-to-code` (the prerequisite), then `get_metadata` on the page or section to find
  the sibling frames, and `get_screenshot` and `get_design_context` on each node. When no node is
  passed, a `design-spec` note's node ids are the nodes to read. Frames are expected when a Figma
  node or URL was supplied or the note cites node ids; if they are and the Figma MCP server isn't
  connected, say so and stop unless the user supplies screenshots and node ids. Otherwise (a brief
  alone, or a `design-spec` note with no node ids) run brief-only: still write the packet, with
  sections 3, 4 and 6 saying "no frames yet". A note with no node ids also gets an open question for
  the missing frame ids.
- **The `design-spec` note**, if there is one: the Step 5 note in the frame description or the reply.
  It is a claim about the frames. Check it against them.
- **The brief**, if there is one: who asked for what, and why.
- **The house.** `${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md`,
  `${CLAUDE_PLUGIN_ROOT}/docs/design-decisions.md`, `${CLAUDE_PLUGIN_ROOT}/docs/figma-screens.md`, and
  the lenses in `${CLAUDE_PLUGIN_ROOT}/docs/lenses/`. Look up values in
  `${CLAUDE_PLUGIN_ROOT}/tokens/design-tokens.json` by key; don't read the whole file.
- **A previous packet**, if one was passed. Go to §5.

## 2. Pick the mode, and name it in the packet header

**Design-only:** no app repo is readable. Work from the inputs above. You don't know what ships, so
every row that depends on it says `Confirm against shipped`, with the platform and what to look at.
Never fill one in from memory or from what the frames imply.

**Full context:** an app repo is readable, on its own or in a workspace that holds both apps. Record
the commit read for each repo.

- With `.claude/docs/design/implementation.md` in the repo (iOS), read the repo's
  `.claude/docs/design/components.md`. If that repo is the working directory, run
  `flipcash-design:design-surveyor` on the affected screens. The surveyor needs the app repo as its
  working directory, so from anywhere else (a multi-repo orchestrator workspace, for example) don't
  run it: inspect the app repo's files directly and read-only, using the "Surveyor" section of its
  `implementation.md` for folders and grep commands, and mark those rows `direct read, no surveyor`.
- Without it (Android today), the surveyor can't run. Read the screens, their menus and their string
  resources directly, and mark those rows `direct read, no catalog` so a reviewer knows the coverage
  is weaker.
- For what data exists, read the protocol definitions and the client code that calls them. The apps
  don't vendor protos, so something missing from an app repo is `Confirm with eng`; call it unbacked
  only after reading the contract.
- With one app of two, the other app's rows stay `Confirm against shipped`.

## 3. Audit

Work through all eight. A section that doesn't apply says why in one line; it isn't dropped.

1. **Keep / Change / Remove.** List what ships on the affected surfaces first, then match the frames
   to that list. Starting from the frames misses whatever they left out. Count screens, rows, menu
   and overflow items, long-press and swipe actions, badges, banners, and secondary entry points
   (deep links, share, moderation actions, management lists). Each gets `Keep as shipped`, `Change`,
   or `Remove`. A `Remove` says where its action goes, or that the action goes away. Something that
   ships and isn't in the frames is neither kept nor deleted: it is a question, unless the brief or a
   decision row settles it.
2. **Who sees what.** Surface by role by permission. Find the axes this feature actually varies on,
   for example public or private, host or member or non-member or pending, signed in or out, payer or
   recipient, first run or returning, entered from inside the flow or from a link. Name each gate in
   product terms ("can remove members"), and say what a person without it sees: hidden, disabled, or
   a different control. A combination with no frame is a row, not an omission.
3. **States, overlays and motion.** Run the states checklist and rules in
   `${CLAUDE_PLUGIN_ROOT}/docs/lenses/states-and-copy.md` over each surface, plus partial or
   unavailable data, muted, disabled or read-only, scrolled, and each sheet, dialog and menu. Mark each
   `Drawn (node <id>)`, `Use shipped` or `Needed`. `Use shipped` needs the shipped state to have been
   seen; in design-only mode it is `Confirm against shipped`. For motion, name the preset or token
   for each enter, exit and reflow, the Reduce Motion behavior
   (`${CLAUDE_PLUGIN_ROOT}/docs/lenses/motion.md` 15), and what happens when the surface is dismissed
   mid-transition or two things present at once.
4. **Copy.** Every string verbatim from the frame or the app: titles, buttons, subtitles,
   placeholders, toasts, alerts, errors, destructive confirmations. A state that needs words and has
   none is `Needed`; don't write the line for it. When both apps were read and their strings differ
   for the same place, show both and raise a question: owned by Aiden when the difference is tone,
   voice or two defensible wordings (`${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` §7), and by
   Product when the strings differ in what they promise about the product, its behavior or a policy.
5. **Feasibility and data.** For each number, list, name, image and action in the frames, say what
   supplies it: the contract, the client, or nothing found. A roster or total the API doesn't
   return, an endpoint that isn't built and an OS or hardware limit are each a `Blocker` or a
   `Server dependency`. So is anything that touches a load-bearing wall
   (`${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` §6). Every load-bearing wall and every server or
   protocol dependency also gets a blocker question owned by Brandon, with `Blocks` set to the
   affected slice. In design-only mode an unknown is `Confirm with eng` with the specific thing to
   confirm; when the wall or dependency is evident without the code, raise the Brandon question
   anyway.
6. **Design self-conflicts and taste calls.** Look for what will make a dev pick one of two answers:
   - a note that disagrees with its frame on a width, fill, opacity or behavior
   - a value that disagrees with its token in `design-tokens.json` (give the key and its `status`).
     Token colors are iOS's dark values under code names, so compare dark frames only and match by
     role; a value with no matching token is not a conflict, and a light frame isn't one either,
     since `figma-screens.md` designs both appearances
   - the same job drawn with two different components, or a detached or lookalike component
   - mock data that is wrong: sums that don't add, amounts or dates formatted unlike the app's
   - overlapping sibling layers or overlays that would export as one image or as the wrong one; give
     the node to export
   - a frame that contradicts a row in `${CLAUDE_PLUGIN_ROOT}/docs/design-decisions.md`; cite the date

   Before raising something as open, check the decision log: a settled call is cited, not re-asked.
   Calls reserved for Aiden (`${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` §7) are listed with the
   options and the rule that applies, without a recommendation on feel. This is not a critique. For
   a review of the frames against the lenses, point to `/flipcash-design:critique` or link its
   existing findings; don't re-run or re-write them here.
7. **Open questions.** Everything unresolved from 1–6 goes in one table and is raised at once. Don't
   stop to ask them one at a time while writing. Each row has an owner (Design, Product, Aiden,
   Brandon or Eng), a proposed default, what that default costs if it's wrong or later reversed, and
   `Blocks`: the slice or surface that can't be built until it is answered, or `nothing`. Scope
   `Blocks` as narrowly as is true, so one open question doesn't hold work that doesn't depend on
   it. On a row owned by Aiden, the default is only what eng builds while waiting (usually the
   shipped behavior), or `none, waits on Aiden`. On a blocker row owned by Brandon, it is
   `none, waits on Brandon`.
8. **Rollout, platform and analytics.** The feature flag and audience (everyone, or gated and on
   what), the reference platform (iOS unless the brief says otherwise), and any new analytics event
   or metric with the question it answers. An unknown here is a row in 7.

## 4. Write the packet

One markdown file, in the working directory unless the user names a place. Use this skeleton and
these headings, so two packets can be compared:

```markdown
# <Feature> — Engineering Handoff Packet

- Figma: file `<file key>`, nodes <id, id, …>
- Revision: <Figma version id, `lastModified` timestamp, or snapshot id and how it was made; `unverifiable` if none>, read <YYYY-MM-DD>
- Mode: <Design-only | Full context: iOS `<sha>`, Android `<sha>`>
- Inputs: <design-spec note, brief, previous packet>
- Status: <n> open questions, <n> blockers. Can start now: <slices no open row blocks>

## 1. Keep / Change / Remove
| Element | Ships today (iOS / Android) | Figma | Disposition | Detail or Q |
|---|---|---|---|---|

## 2. Who sees what
| Surface | <role or variant> | <role or variant> | Gate | Q |
|---|---|---|---|---|

## 3. States, overlays and motion
| Surface | State or overlay | Status | Notes or Q |
|---|---|---|---|

| Transition | Preset or token | Reduce Motion | Interrupted | Q |
|---|---|---|---|---|

## 4. Copy
| Where | String | Source | Q |
|---|---|---|---|

## 5. Feasibility and data
| The design assumes | Backed by | Status | Q |
|---|---|---|---|

## 6. Design conflicts and taste calls
| Node | Conflict or call | Evidence | Q |
|---|---|---|---|

## 7. Open questions
| ID | Question | Evidence | Owner | Proposed default | Cost of default | Blocks | Answer |
|---|---|---|---|---|---|---|---|

## 8. Rollout, platform and analytics
- Flag and audience:
- Reference platform:
- Analytics:
```

`Revision` has to tell two reads on the same day apart. Use the Figma version id or `lastModified`
timestamp if a tool returns one; otherwise record a snapshot id someone else can reproduce, such as
a SHA-256 of the inspected nodes' metadata or exports, with the nodes and method. With none of
these, write `unverifiable`; the read date is not a revision. A brief-only packet writes
`no frames` on the Figma and Revision lines.

Question ids are `Q1`, `Q2`, and so on, and the `Q` cells in sections 1–6 point at them. `Evidence`
is what the question rests on: the node id and what it shows, or the shipped screen and what it
does. `Answer` starts empty for the reviewer to fill in.

Never put a `figma.com` link in the packet. Cite nodes by id (`node 14847:6754`); the file key in the
header is enough to find them.

## 5. Update an existing packet

When the input is a previous packet and a newer revision of the frames:

1. Re-read every node in the header, and look for frames added beside them.
2. Diff against what the packet says it saw. The frames count as unchanged only when the recorded
   version id, `lastModified` or snapshot id matches the current one; a matching read date proves
   nothing. If either side has none, mark the comparison incomplete in `## Changes since`, and
   re-check every row against the current frames. In full context, diff the app repos from the
   recorded commits too.
3. For each answered question, check its `Evidence`. If it still holds, keep the row and its answer
   untouched. If it doesn't, update the `Evidence` cell to what is true now and set `Answer` to
   `Reopened (was: <old answer>)`.
4. New gaps take the next unused id. Never renumber or reuse an id: people cite them in threads and
   PRs.
5. Update the header, and add `## Changes since <previous date>` under it listing only what is new,
   changed, reopened or resolved. Report that list in chat instead of the whole packet.

## 6. Report

Give the packet's path and, in chat: what can start now, the blockers, and the open questions grouped
by owner.

## Hard rules

- Nothing is posted, sent or uploaded (gist, PR, Slack, Notion, a Figma comment) without an explicit
  yes in chat naming where it goes.
- No edits to Figma frames or app code from this skill. A frame that needs fixing is a row in the
  packet.
- A gap is reported as a gap. Don't invent a state, a string, a permission or an endpoint to make a
  table complete.
- Never decide feel or pick between two defensible options. Those are Aiden's.
