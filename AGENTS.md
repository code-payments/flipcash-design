# flipcash-design: start here

This repo is the Flipcash House Standard plus the skills that apply it. You may be reading it through
a GitHub connection, a checkout, or an upload, with no skills installed. Nothing here needs
installing: read the file a request points to and follow it.

## Pick the skill

Read the `SKILL.md` for the job, then follow it. Say which one you chose.

| The person wants | Read |
|---|---|
| A product idea turned into a Figma spec | `skills/design-spec/SKILL.md` |
| A review of a frame, screen, PR or branch against the standard | `skills/critique/SKILL.md` |
| The gaps in a design worked through while frames are still changing, or "what will eng ask about this" | `skills/preflight/SKILL.md` |
| A design taken to engineering: packet checked, briefs written | `skills/handoff/SKILL.md` |
| A punch list of what drifted (needs an app checkout) | `skills/walkthrough/SKILL.md` |

When unsure between `preflight` and `handoff`: use `preflight` while the design is still changing,
and `handoff` when it is ready to go to engineering. `handoff` also runs the whole audit when no
packet exists yet.

## Paths

A skill writes house files as `${CLAUDE_PLUGIN_ROOT}/docs/...`. When you are reading this repo, that
root is the directory this file is in, so `${CLAUDE_PLUGIN_ROOT}/docs/design-standard.md` is
`docs/design-standard.md` here. Each skill's "Where the house files are" lists the other cases.

## What you may not have

- **No `gh` or `git`:** read repo files directly. A skill step that needs a command on an app repo
  is not available; the skill says what to mark instead (such as `Confirm against shipped`).
- **No app repo:** run design-only. Never fill in what ships from memory.
- **Agents in `agents/`** (`design-critic`, `design-surveyor`, `design-carpenter`) are not
  registered outside Claude Code. When a skill calls one, read its file and do that role yourself.
- **No Figma connection:** the skills that read frames stop and say so, unless the person supplies
  screenshots and node ids.
- **Slash commands** such as `/flipcash-design:preflight` are Claude Code only. Treat them as the
  skill's name.

## Always

- Taste calls and anything the skills mark as reserved for Design are listed with options, not
  decided.
- Nothing is posted, sent or uploaded (Slack, a PR, a Figma comment) without a yes naming where.
- Don't put `figma.com` links in a handoff packet or brief; cite node ids.
