---
name: handoff
description: Take an Engineering Handoff Packet to engineering. Reads the packet design has been working through with `preflight` (or builds one from scratch when there is none), checks it is still current against the frames and shipped code, applies the last answers, then writes the client and server orchestrator briefs and reports which slices can start. Use when someone says "hand this off to engineering", "handoff packet for this design", "is this design ready for eng", "prep this for engineering", "update the handoff packet", or "generate the orchestrator briefs from this packet". Not for session handoff notes between agents.
argument-hint: "<figma node or url, or design-spec note> [<preflight or previous packet to update>] | briefs <answered packet>"
---

# Handoff

Handoff is the last step before engineering builds. Design iterates on the packet earlier, with
`preflight`; handoff freezes it and sends it on. The method (inputs, audit, packet skeleton, update
rules, hard rules) is in `${CLAUDE_PLUGIN_ROOT}/docs/handoff-audit.md`. Read it first: §1–§5 below
mean its sections.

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

## Pick the path

- **A packet from `preflight` (or an earlier handoff) was passed or sits beside the frames.** Run
  its §5 update: re-read the frames, diff each repo from its recorded SHA, keep answers whose
  evidence still holds, reopen the rest. Set `Phase: Handoff`. Audit only what the diff touched and
  any section preflight marked `Not audited`. Don't redo settled rows.
- **No packet.** Nothing was ironed out ahead of time, so run the whole method: §1 to §4, then
  continue here. Set `Phase: Handoff`.

Either way, the answers the person running this can give are taken now (see Report), then the briefs.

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
§4), the deferred slices with the question ids they wait on, the blockers by owner (Client and Server),
and the open questions grouped by owner.

If the person running the skill can still answer open questions, offer to resolve their rows now,
before the briefs go to engineering. Write each answer into its `Answer` column and update the ready
slices and the Status line. If briefs were already generated, refresh the ones the answers affect.
What stays open should be only what needs another owner, such as Client or Server.

The hard rules in the method doc apply. Briefs are written to files and not dispatched.
