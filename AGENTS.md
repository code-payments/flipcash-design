# flipcash-design

This repo holds the Flipcash House Standard and ships it as agent skills and a Claude Code plugin.
Aiden owns it, and taste calls are his.

You may be reading it through a GitHub connection, a checkout, or an upload, with no skills
installed. Nothing here needs installing: read the file a request points to and follow it. The
skills install with `npx skills add` or as part of the Claude Code plugin (see `README.md`), which
namespaces them as `/flipcash-design:<skill>`.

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

## Designing a screen in Figma

Read these before building anything:

1. `docs/figma-screens.md`: the Screen Kit. Every frame is an instance of a Screen component, filled
   through its slots from the Components – Flipcash library.
2. `docs/design-standard.md`: what Flipcash is, the principles, the patterns.
3. `docs/lenses/layout-and-hierarchy.md` and `docs/lenses/states-and-copy.md`.
4. `docs/design-decisions.md` for anything that looks settled.

Figma work needs the Figma MCP server, set up as the README describes.

## Changing the standard

- Keep lens rule numbers stable. Decisions and reviews cite them ("layout lens 17").
- `docs/design-decisions.md` is dated and newest first. A decision that becomes a rule also lands in
  `docs/design-standard.md`.
- No app code here. A rule's code form lives in the app repo's `.claude/docs/design/implementation.md`,
  its components in that repo's `.claude/docs/design/components.md`.
- Skills and agents reference this repo's files as `${CLAUDE_PLUGIN_ROOT}/docs/...`. Plain `docs/...`
  paths only work when the agent is opened in this repo. The root resolves in this order, and each
  `SKILL.md` repeats it under "Where the house files are":
  1. `${CLAUDE_PLUGIN_ROOT}`, if set. Claude Code fills it in for a plugin install.
  2. Two directories up (`../..`) from the `SKILL.md`, symlinks resolved, if
     `docs/design-standard.md` is there: a repo checkout or a symlinked install.
  3. The `SKILL.md`'s own directory, if `docs/design-standard.md` is there: a zip upload built by
     `scripts/build-skill-zips.sh`. A zip carries `docs/`, `tokens/` and `agents/` and no `skills/`,
     so a path a skill needs from anywhere else in the repo won't resolve there.
  4. `code-payments/flipcash-design` on `main`, read-only, via `gh api` or a fetched local clone: a
     skill installed on its own, such as in `~/.agents/skills/<name>/`.
- The agents in `agents/` are registered only by the Claude Code plugin. A skill that calls one also
  names its file, so another harness reads the file and runs the role itself or in its own subagent.
  Keep that fallback beside any new call.
