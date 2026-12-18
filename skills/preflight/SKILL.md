---
name: preflight
description: Work an Engineering Handoff Packet while the design is still changing. Audits the frames against what ships (reading the app repos when they are available), writes the packet, and works through its open questions with the designer in the session, then re-runs as the frames change with question ids kept stable. Writes no orchestrator briefs and doesn't send anything to engineering; `handoff` does that when design is ready. Use when someone says "preflight this design", "what gaps are left in this design", "what will eng ask about this", "work through the open questions", "iron out the loose ends before handoff", or "re-run the packet after my changes". Not for session handoff notes between agents.
argument-hint: "<figma node or url, or design-spec note> [<packet to update>]"
---

# Preflight

Preflight is the design-phase half of handoff. Run it while frames are still changing: it finds the
gaps engineering would ask about, the designer closes them in Figma or answers them in the session,
and the next run picks up where this one stopped. When design is ready, `handoff` takes the same
packet, checks it is still current, and writes the briefs. Anything preflight settles is not
re-asked then.

The method (inputs, audit, packet skeleton, update rules, hard rules) is in
`${CLAUDE_PLUGIN_ROOT}/docs/handoff-audit.md`. Read it first: §1–§5 below mean its sections.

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

## Run it

1. **No packet passed:** run §1 to §4. Read the app repos when they are readable (full context), so
   the packet says what ships, not `Confirm against shipped`. Use design-only mode only when no repo
   is. Set `Phase: Preflight`, and write every section as far as the inputs allow.
2. **A packet was passed:** run its §5 update, so answered rows stay and ids stay stable. Report
   `## Changes since` instead of the whole packet.

Preflight writes no briefs. The Status line still lists the ready slices, so design can see what
engineering could start on, but nothing is handed over.

## Work the questions in the session

This is the point of preflight. After writing or updating the packet, go through the open questions
with the person running it, grouped by who can settle them:

- **Fixable in the frames** (a missing state, a frame that disagrees with its note, a detached
  component): name the node and what to change. They fix it in Figma and re-run; don't edit Figma
  from here.
- **Answerable by them** (Design or Product rows): ask, write the answer into the row's `Answer`
  column, update the sections that cited it, and recount Status and the ready slices.
- **Not theirs** (Client and Server rows, and taste calls the standard reserves in its §7): leave them open with their
  proposed default, and list them so the person can take them to the owner.

Ask one group at a time, and don't invent an answer to fill a row. Answers given here count as
settled in `handoff`.

## Report

Give the packet's path and, in chat: what changed since the last run, the questions still open
grouped by owner, what the designer should fix in the frames, and what is left before handoff.
Say plainly when the open rows are only ones another owner can close; that is when to run `handoff`.
