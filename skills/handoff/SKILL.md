---
name: handoff
description: Turn a Figma design, a design-spec note or a product brief into one version-pinned Engineering Handoff Packet for design and product to review before engineering starts, covering what stays or goes from the shipped app, legacy state and edge cases, who sees what, states, copy, server and proto feasibility and every open question in one batch. Once questions are answered, writes the client and server orchestrator briefs from it. Use when someone says "engineering handoff packet", "handoff packet for this design", "is this design ready for eng", "prep this for engineering", "what will eng ask about this design", "update the handoff packet", or "generate the orchestrator briefs from this packet". Not for session handoff notes between agents.
argument-hint: "<figma node or url, or design-spec note> [<previous packet to update>] | briefs <answered packet>"
---

# Handoff

The point of this skill is to close gaps and drive open questions down before handoff, so
engineering isn't hunting for expectations or pinging people mid-build. Anything the frames, shipped
code, protos, server, `design-standard.md` or `design-decisions.md` answer is settled in the packet;
a lookup never becomes a question.

You are writing the packet engineering builds from: one markdown file that says what to build and
lists what is still undecided. Design and product review it and fill in the answers before
engineering starts. It states what user-visible capability, data and constraints are required, and
what exists or is missing today. It has no architecture, file paths to edit, task breakdown or
estimates; those belong to the client and server teams. The orchestrator briefs in §6 add slice
boundaries and acceptance criteria, and still no architecture, file paths or estimates.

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

## 1. Gather the inputs

- **The frames.** Every node for the flow, including state frames, sheets, menus and notes frames.
  From a URL, take the file key and the `node-id`, with its `-` turned into `:`. Call the Figma MCP
  tools directly: `get_metadata` on the page or section to find the sibling frames, then
  `get_screenshot` and `get_design_context` on each node. In Claude Code, load
  `figma:figma-design-to-code` (and `figma:figma-use` before any `use_figma` call) first if
  installed. When no node is passed, a `design-spec` note's node ids are the nodes to read. Frames
  are expected when a Figma node or URL was supplied or the note cites node ids; if they are and the Figma MCP server isn't
  connected, say so and stop unless the user supplies screenshots and node ids. Otherwise (a brief
  alone, or a `design-spec` note with no node ids) run brief-only: still write the packet, with
  sections 3, 4 and 6 saying "no frames yet". A note with no node ids also gets an open question for
  the missing frame ids.
- **How to read them.**
  - A page or section input means discover frames downward. `Archive` and `Future ideas` sections
    are out of scope; if an in-scope note points into one, raise it as a question.
  - Check each frame's sibling overlays now. They change what the frame says.
  - `get_metadata` can truncate or omit copy inside component instances. Read it from a screenshot,
    or with a read-only `use_figma` call.
  - When `get_metadata` or an export hits a tool limit, read the page one section at a time, with
    screenshots 2600px or less on the long side.
- **Notes and comments.** Read overview, label and note frames, and the Figma comments on the nodes
  (`get_comments`); if comments can't be read, say so in `Inputs`. A claim about the baseline
  ("replaces X", "same tray as chat") is checked against the shipped code before frames are matched
  to it. When the code shows a note misnames the baseline, correct it in section 1 of the packet
  (and section 6 if relevant), audit against what ships, and don't ask Design to confirm the
  replacement. In design-only mode the claim is `Confirm against shipped`.
- **The `design-spec` note**, if there is one: the Step 5 note in the frame description or the reply.
  It is a claim about the frames. Check it against them.
- **The brief**, if there is one: who asked for what, and why.
- **The house.** `${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md`,
  `${CLAUDE_PLUGIN_ROOT}/docs/design-decisions.md`, `${CLAUDE_PLUGIN_ROOT}/docs/figma-screens.md`, and
  the lenses in `${CLAUDE_PLUGIN_ROOT}/docs/lenses/`. Look up values in
  `${CLAUDE_PLUGIN_ROOT}/tokens/design-tokens.json` by key; don't read the whole file (when it comes
  from `gh api`, pipe it to `jq`).
- **A previous packet**, if one was passed. Go to §5, or to §6 if the ask is briefs.

## 2. Pick the mode, and name it in the packet header

**Design-only:** no app repo is readable. Work from the inputs above. You don't know what ships, so
every row that depends on it says `Confirm against shipped`, with the platform and what to look at.
Never fill one in from memory or from what the frames imply.

**Full context:** an app repo is readable, on its own or in a workspace that holds both apps.

Read every repo (app, protocol, server) at `origin/<default branch>` after a fetch, with `git show`
and `git grep` on that ref. The checked-out HEAD may be stale or on someone's branch. Resolve the
default from `origin/HEAD` rather than assuming `main`, and record the commit SHA read per repo.

- With `.claude/docs/design/implementation.md` in the repo (iOS), read the repo's
  `.claude/docs/design/components.md`. If that repo is the working directory and its checkout is at
  the recorded SHA, run `flipcash-design:design-surveyor` on the affected screens (if that agent
  isn't registered, read `${CLAUDE_PLUGIN_ROOT}/agents/design-surveyor.md` and execute that role
  directly or via your harness's subagent tool). Otherwise (a
  multi-repo orchestrator workspace, or a checkout on another commit) don't run it: read the app
  repo at the ref, using the "Surveyor" section of its `implementation.md` for folders and grep
  commands, and mark those rows `direct read, no surveyor`.
- Without it (Android today), the surveyor can't run. Read the screens, their menus and their string
  resources directly, and mark those rows `direct read, no catalog` so a reviewer knows the coverage
  is weaker.
- For what data exists, read the client code that makes the call, the upstream protos, and the
  server code behind it. Read upstream and server repos locally or read-only with `gh`, and record
  their SHAs too; each client-protocol package's lock file names the upstream commit it was
  generated from. When upstream isn't readable, fall back to the client-protocol package; when the
  server isn't, server behavior is `Confirm with eng`.
- The apps don't vendor protos, so something missing from an app repo is `Confirm with eng`; call it
  unbacked only after reading the contract.
- Code existing is not shipping. Check for a feature flag or a hard-coded-off branch before calling
  a surface, state or RPC call shipped, in any section below, and name the gate if there is one.
- With one app of two, the other app's rows stay `Confirm against shipped`.

## 3. Audit

Work through all eight. A section that doesn't apply says why in one line; it isn't dropped.

1. **Dispositions, legacy and migration.** List what ships on the affected surfaces first, then
   match the frames to that list. Starting from the frames misses whatever they left out. Count
   screens, rows, menu and overflow items, long-press and swipe actions, badges, banners, and
   secondary entry points (deep links, push notifications, share, secondary menus and sheets,
   moderation actions, management lists). Each element gets one of five dispositions:
   - `Keep as shipped`
   - `Add`: new in the frames, ships nowhere today
   - `Change`
   - `Remove`: says where its action goes, or that the action goes away
   - `Undecided`: ships today and is absent from the frames, with no note, brief or decision row
     that settles it. It gets a question; it is never silently dropped or guessed. The shipped
     surface a note replaces, even under the wrong name, is `Change` or `Remove`, not `Undecided`.

   Then audit what the change does to what already exists: users holding legacy state or data
   (values in a removed field, muted chats, moderation lists, saved settings), older app versions
   still in the wild reading new data or calling a changed API, and existing deep links and push
   notifications that land on an affected surface. Each gets a row in the legacy table with what
   happens to it, or a question.
2. **Who sees what.** Surface by role by permission. Find the axes this feature actually varies on,
   for example public or private, host or member or non-member or pending, signed in or out, payer or
   recipient, first run or returning, entered from inside the flow or from a link. Name each gate in
   product terms ("can remove members"), and say what a person without it sees: hidden, disabled, or
   a different control. A combination with no frame is a row, not an omission.
3. **States, edge cases, overlays and motion.** Run the states checklist and rules in
   `${CLAUDE_PLUGIN_ROOT}/docs/lenses/states-and-copy.md` over each surface, plus each sheet, dialog
   and menu, and these where they can happen: offline, partial or unavailable data, zero state, max
   length and truncation, muted, disabled or read-only, scrolled, an interrupted flow (backgrounded,
   dismissed, killed), and a race (double tap, the data changing under an open surface). Mark each
   `Drawn (node <id>)`, `Use shipped` or `Needed`. `Use shipped` needs the shipped state to have been
   seen; in design-only mode it is `Confirm against shipped`.

   For motion, name the preset or token for each enter, exit and reflow, the Reduce Motion behavior
   (`${CLAUDE_PLUGIN_ROOT}/docs/lenses/motion.md` 15), and what happens when the surface is dismissed
   mid-transition or two things present at once. In a file with no prototype reactions, motion read
   off notes or labels is marked `inferred (no prototype reaction)`.
4. **Copy.** Every string verbatim from the frame or the app: titles, buttons, subtitles,
   placeholders, toasts, alerts, errors, destructive confirmations. A state that needs words and has
   none is `Needed`; don't write the line for it. When both apps were read and their strings differ
   for the same place, show both and raise a question: owned by Aiden when the difference is tone,
   voice or two defensible wordings (`${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` §7), and by
   Product when the strings differ in what they promise about the product, its behavior or a policy.
5. **Feasibility and data.** For each number, list, name, image and action in the frames, say what
   supplies it: the RPC or proto field, the client, or nothing found, and whether the server behaves
   as drawn where that was readable. A roster or total the API doesn't return, a capability the
   server doesn't have and an OS or hardware limit are each `Unsupported` or a `Server dependency`,
   with a question whose `Blocks` names what can't be built. State what the design requires and what
   is missing; how the server or client closes the gap is engineering's to decide.

   Raise a blocker question owned by Brandon, with `Blocks` set to the affected slice, only for:
   - a load-bearing wall (`${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` §6)
   - required data or an action the current RPCs and proto fields don't supply as drawn
   - a server-behavior gap that blocks what is drawn

   An RPC that already ships and doesn't change is cited as backing and raises nothing. In
   design-only mode an unknown is `Confirm with eng` with the specific thing to confirm; when one of
   the three is evident without the code, raise the Brandon question anyway.
6. **Design self-conflicts and taste calls.** Look for what will make a dev pick one of two answers:
   - a note that disagrees with its frame on a width, fill, opacity or behavior
   - a value that disagrees with its token in `design-tokens.json` (give the key and its `status`).
     Token colors are iOS's dark values under code names, so compare dark frames only and match by
     role. A value with no matching token is not a token conflict, and neither is a light frame's
     value; whether light is in scope is the house-source question below
   - two house sources that disagree on something this design depends on: `design-standard.md`
     against `design-tokens.json` or `figma-screens.md` (a drifted value, dark-only against light
     and dark). Quote both and raise a question; don't pick one
   - the same job drawn with two different components, or a detached or lookalike component
   - mock data that is wrong: sums that don't add, amounts or dates formatted unlike the app's
   - overlapping sibling layers or overlays that would export as one image or as the wrong one; give
     the node to export
   - a frame that contradicts a row in `${CLAUDE_PLUGIN_ROOT}/docs/design-decisions.md`

   Before raising something as open, check the decision log: a settled call is cited, not re-asked.
   A citation gives the row's date and quotes its text exactly; a paraphrase can change the call.
   Calls reserved for Aiden (`${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` §7) are listed with the
   options and the rule that applies, without a recommendation on feel. This is not a critique. For
   a review of the frames against the lenses, point to the `critique` skill
   (`/flipcash-design:critique` in Claude Code) or link its existing findings; don't re-run or
   re-write them here.
7. **Open questions.** Everything unresolved from 1–6 goes in one table and is raised at once. Don't
   stop to ask them one at a time while writing. Each row has an owner (Design, Product, Aiden,
   Brandon or Eng), a proposed default, what that default costs if it's wrong or later reversed, and
   `Blocks`: the slice or surface that can't be built until it is answered, or `nothing`. Scope
   `Blocks` as narrowly as is true, so one open question doesn't hold work that doesn't depend on
   it. On a row owned by Aiden, the default is only what eng builds while waiting (usually the
   shipped behavior), or `none, waits on Aiden`. On a blocker row owned by Brandon, it is
   `none, waits on Brandon`. In full context, look in the code before giving a question to Eng: what
   the code answers is a finding, not a question.

   Don't open a question to confirm an intentional replacement or redesign; it was designed for a
   reason. Questions are for real gaps: a silent drop (shipped, neither drawn nor mentioned), an
   unaddressed consequence (a removal that strands a surviving flow, Block now exiting a group), a
   conflict, or a missing state or owner.
8. **Rollout, platform and analytics.** The feature flag and audience (everyone, or gated and on
   what), the reference platform (iOS unless the brief says otherwise), and any new analytics event
   or metric with the question it answers. An unknown here is a row in 7.

## 4. Write the packet

One markdown file, in the working directory unless the user names a place. Use this skeleton and
these headings, so two packets can be compared:

```markdown
# <Feature> — Engineering Handoff Packet

- Figma: file `<file key>`, nodes <id, id, …>
- Revision: <Figma version id, `lastModified` timestamp, or `sha256:<hex>` and its method; `unverifiable` if none>, read <YYYY-MM-DD>
- Mode: <Design-only | Full context: iOS `<sha>`, Android `<sha>`, protocol `<repo@sha, …>`, upstream `<repo@sha, …>`, server `<repo@sha, …, or not readable>`>
- Inputs: <design-spec note, brief, previous packet>
- Status: <n> open questions, <n> blockers, i.e. questions that block a slice (<n> Brandon). Can start now: <ready slices>

## 1. Keep / Add / Change / Remove / Undecided
| Element | Ships today (iOS / Android) | Figma | Disposition | Detail or Q |
|---|---|---|---|---|

| Legacy state, older client or entry point | What happens to it | Q |
|---|---|---|

## 2. Who sees what
| Surface | <role or variant> | <role or variant> | Gate | Q |
|---|---|---|---|---|

## 3. States, edge cases, overlays and motion
| Surface | State, edge case or overlay | Status | Notes or Q |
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

A **blocker**, in the Status count and the report, is any open question whose `Blocks` cell isn't
`nothing`, whoever owns it. Count the Brandon ones separately.

A slice is **ready** only when no open question blocks it and it rests on no row still marked
`Confirm against shipped` or `Confirm with eng`. Otherwise it is deferred. Every unconfirmed item
that defers a slice gets a question id: cite it in the row's `Q` cell and name the slice in the
question's `Blocks`. The Status line, the briefs in §6 and the report in §7 all use this rule.

`Revision` has to tell two reads on the same day apart. Use the Figma version id or `lastModified`
if a tool returns one. Otherwise hash the metadata, not screenshots or exports, whose bytes vary
between reads: take the XML from `get_metadata` for each node in the header, in the header's order,
join them, collapse every run of whitespace to one space, trim, and SHA-256 the UTF-8 bytes. Record
`sha256:<hex>` and `get_metadata, normalized`. With neither, write `unverifiable`; the read date is
not a revision. A brief-only packet writes `no frames` on the Figma and Revision lines.

Question ids are `Q1`, `Q2`, and so on, and the `Q` cells in sections 1–6 point at them. `Evidence`
is what the question rests on: the node id and what it shows, or the shipped screen and what it
does. `Answer` starts empty for the reviewer to fill in.

Never put a `figma.com` link in the packet or a brief. Cite nodes by id (`node 14847:6754`); the file key in the
header is enough to find them.

## 5. Update an existing packet

When the input is a previous packet and a newer revision of the frames:

1. Re-read every node in the header, and look for frames added beside them.
2. Diff against what the packet says it saw. The frames count as unchanged only when the recorded
   version id, `lastModified` or snapshot hash matches the current one; a matching read date proves
   nothing. A metadata hash doesn't cover fills or all instance copy, so on a hash match still
   re-read the copy and screenshots. If either side has no revision, mark the comparison incomplete
   in `## Changes since`, and re-check every row against the current frames. In full context, diff
   each repo from its recorded SHA to its current `origin/<default branch>`.
3. For each answered question, check its `Evidence`. If it still holds, keep the row and its answer
   untouched. If it doesn't, update the `Evidence` cell to what is true now and set `Answer` to
   `Reopened (was: <old answer>)`.
4. New gaps take the next unused id. Never renumber or reuse an id: people cite them in threads and
   PRs.
5. Update the header, and add `## Changes since <previous date>` under it listing only what is new,
   changed, reopened or resolved. Report that list in chat instead of the whole packet. A packet on
   older headings moves to the §4 skeleton, with its question ids kept.

## 6. Generate briefs

On request, once a packet's questions are answered, or earlier for the slices that are ready (§4).
Before writing any brief, run the §5 freshness check, even if nothing appears to have moved: §5
steps 1 and 2, including the copy and screenshot re-read on a hash match and the full row re-check
when either side has no revision. If it finds a change or the comparison is incomplete, finish the
§5 update first and write the briefs from the updated packet.

Write one markdown file per brief, beside the packet:

- **Client Orchestrator Brief**, for `flipcash-client-orchestrator`.
- **Server / Protocol Brief**, only when section 5 of the packet has a `Server dependency` or a gap
  in the current contract or server behavior. It states the required capabilities, data and behavior
  constraints, legacy and older-client compatibility, and outcomes the server team can verify. RPC
  design, proto shape and server architecture are left to the server team, including in its slices
  and acceptance criteria.

Each stands alone, so the orchestrator builds from it without re-inferring intent from the frames,
and carries what applies to its side:

1. The packet it came from, Figma file key, node ids and `Revision`, and the SHAs read
2. Settled Keep / Add / Change / Remove decisions
3. Legacy, migration and older-client rules
4. Edge cases and states, with the behavior for each
5. Exact copy
6. Slices: ready, and deferred with the question id each waits on. When client work waits on
   the server brief, name the capability it waits on
7. Acceptance criteria per ready slice, each checkable by running the app, a test or a call

Only answered rows and the defaults of rows that block nothing go in as decisions, and a default is
labelled as one. Slices are ready or deferred by the rule in §4. If writing a brief turns up a new
gap, it goes into the packet as the next question id, not into the brief as a choice.

## 7. Report

Give the packet's path (and any briefs' paths) and, in chat: what can start now (the ready slices,
§4), the deferred slices with the question ids they wait on, the blockers with Brandon's called out, and the open questions grouped by owner.

If the person running the skill can answer some of the open questions (a designer or PM prepping the
handoff), offer to resolve their rows now, in this session, before the packet or §6 briefs go to
engineering. Write each answer into its `Answer` column and update the ready slices and the Status
line. If §6 briefs were already generated, refresh the ones the answers affect before handoff, so
their settled decisions, defaults and acceptance criteria reflect the new answers. What stays open
should be only what needs another owner, such as Aiden or Brandon.

## Hard rules

- Nothing is posted, sent or uploaded (gist, PR, Slack, Notion, a Figma comment) without an explicit
  yes in chat naming where it goes.
- No edits to Figma frames, app code or server code from this skill. A frame that needs fixing is a
  row in the packet. Briefs are written to files and not dispatched.
- A gap is reported as a gap. Don't invent a state, a string, a permission or an endpoint to make a
  table complete.
- Never prescribe or recommend engineering architecture, in the packet, a brief or a proposed
  default: no RPC names, proto or schema shapes, storage or caching designs, or whether to add an
  endpoint or extend one. Citing what exists today is fine. Architecture is the client and server
  teams'.
- Never decide feel or pick between two defensible options. Those are Aiden's.
