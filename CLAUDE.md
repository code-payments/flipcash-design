# flipcash-design

This repo holds the Flipcash House Standard and ships it as agent skills and a Claude Code plugin.
Aiden owns it, and taste calls are his.

## Designing a screen in Figma

Read these before building anything:

1. `docs/figma-screens.md`: the Screen Kit. Every frame is an instance of a Screen component, filled
   through its slots from the Components – Flipcash library.
2. `docs/design-standard.md`: what Flipcash is, the principles, the patterns.
3. `docs/lenses/layout-and-hierarchy.md` and `docs/lenses/states-and-copy.md`.
4. `docs/design-decisions.md` for anything that looks settled.

The skills in `skills/` install with `npx skills add` or as part of the Claude Code plugin (see
`README.md`): `design-spec` turns an idea into a Figma spec, `critique` reviews a frame against the
standard, `preflight` works the Engineering Handoff Packet with design while frames are still
changing, and `handoff` takes that packet (or builds it from scratch) to engineering. Both follow
`docs/handoff-audit.md`. The plugin namespaces them as `/flipcash-design:<skill>`. Figma work needs the
Figma MCP server, set up as the README describes.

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
