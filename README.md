# flipcash-design

The Flipcash House Standard as agent skills and a Claude Code plugin: the design standard, the
decision log, the Figma Screen Kit and three review lenses, plus the skills and agents that use them.
Designers use it to build Figma screens from the published library. iOS and Android engineers use it
in their app repos to review UI changes against the same rules.

Aiden owns the standard. Taste calls are his.

## Install

The first two paths need read access to this repo on GitHub. A ChatGPT upload needs someone with
that access to build the zips.

### Any agent (Codex, Cursor, Gemini, OpenCode, Claude Code)

```
npx skills add code-payments/flipcash-design
```

This installs the five skills. The docs, tokens and agent role files stay in this repo, and the
skills read them from `main`, so sign in with `gh auth login` or keep a local clone. Run
`npx skills update` to pick up changes to the skills.

For Figma work, connect the Figma MCP server in your agent's MCP settings.

### Claude Code plugin

Adds the three agents and the `/flipcash-design:*` slash namespace, with the docs and tokens
installed beside the skills.

```
/plugin marketplace add code-payments/flipcash-design
/plugin install flipcash-design@flipcash-design
```

To pick up changes, run `/plugin marketplace update flipcash-design`, then update the plugin from the
**Installed** tab in `/plugin` or with `claude plugin update flipcash-design@flipcash-design`.

For Figma work, Figma's plugin brings the MCP server and its skills (`figma:figma-use`,
`figma:figma-design-to-code`):

```
/plugin install figma@claude-plugins-official
```

Then run `/mcp` and authenticate the `figma` server.

### ChatGPT

With the GitHub connector on this repo, no build is needed. Start a chat with:

> Read `AGENTS.md` in `code-payments/flipcash-design`, then run `preflight` on <Figma node or URL>.

`AGENTS.md` maps the request to a skill and says what to do without `gh`, `git` or registered agents.
It runs design-only unless an app repo is connected too. If your workspace allows custom skill uploads
instead, someone with a checkout builds the zips:

```
scripts/build-skill-zips.sh
```

That writes `handoff.zip`, `preflight.zip`, `critique.zip` and `design-spec.zip` to `dist/`. Upload the ones you want
and connect Figma in ChatGPT. `design-spec` hands off to the other three, so upload all four with it.
`handoff` and `preflight` each carry the shared method doc, so either works alone. ChatGPT has no app
repo to read, so both run in design-only mode there and mark what ships as `Confirm against shipped`.

- A zip is a copy of the docs, tokens and skill at the commit it was built from. Rebuild and
  re-upload to pick up changes.
- `critique` can review a Figma frame here. PRs, branches and the working tree need an agent with a
  checkout, and so does `walkthrough`, which has no zip.
- `design-spec` draws frames with the Figma MCP tool `use_figma`. We haven't tested whether
  ChatGPT's Figma connection can do that.

### Designers: the Figma library

Your Figma account needs access to the **Components – Flipcash** library; `docs/figma-screens.md`
gives its file and page ids.

## What's in it

| Path | What it is |
|---|---|
| `docs/design-standard.md` | What Flipcash is, the principles, the patterns, the motion vocabulary |
| `docs/design-decisions.md` | Settled calls, dated, each with its reason |
| `docs/figma-screens.md` | The Screen Kit: how every Figma screen is built |
| `docs/lenses/` | Layout and hierarchy, motion, states and copy: numbered rules a review cites |
| `skills/design-spec` | A product idea to a Figma spec in the house's materials |
| `skills/critique` | Review a PR, branch, screen or Figma frame against the standard |
| `skills/handoff` | Takes the packet to engineering: checks it is still current, applies the last answers, writes a client orchestrator brief (earlier for unblocked slices) and a server/protocol brief only when a server or contract change is needed. With no `preflight` packet it runs the whole audit itself |
| `skills/preflight` | The design-phase half of handoff: audits frames against what ships, writes the packet, works its open questions with the designer and re-runs as frames change, without writing briefs |
| `docs/handoff-audit.md` | The method `preflight` and `handoff` share: inputs, audit, packet skeleton, update rules |
| `skills/walkthrough` | A punch list of what drifted since the last walkthrough |
| `agents/` | `design-critic` judges, `design-surveyor` maps code, `design-carpenter` makes one scoped change. Claude Code registers them from the plugin; in another agent, have it read the file and run the role |
| `tokens/` | The motion, type, color and haptic values both apps test themselves against, and the schema that checks the file |

## App repos

The standard says what to build. Each app keeps its own record of how:

- `.claude/docs/design/components.md`: the component catalog, with each component's code name.
- `.claude/docs/design/implementation.md`: the code forms for each lens rule, and the folders,
  commands and off-limits paths the agents need.

When the skills run inside an app repo, the skills and agents read both files. Without them,
`design-spec` and `critique` work from the Figma library alone, `handoff` marks the rows that need
checking against the shipped app, and the surveyor, carpenter and walkthrough stop. The iOS repo has both files. Android has neither yet (its
`docs/architecture/07-design-system.md` describes the UI modules, not each component) and needs
its own catalog and notes before the code-facing agents can work there.

## Design tokens

`tokens/design-tokens.json` holds the values that have to match across the two apps: springs,
timings, delays, scales, type styles, colors and haptic events. `tokens/design-tokens.schema.json`
(JSON Schema 2020-12) checks its shape. Each token cites the source line it was read from, at the
commits listed under `sources`.

Values follow iOS. Most calls in `docs/design-decisions.md` were made on the iOS app, so a token's
`value` is what iOS ships, and where Android differs, Android changes. A token tied to a decision row
carries the row's date in `decision`.

Names depend on the group. The top-level `keyedBy` map says which platform names each one:

- **Motion and haptics** are keyed by the iOS constant (`ChatMotion.corner`,
  `Metrics.buttonPressScale`). Haptics are keyed by event, since iOS names no event constants.
- **Type and color** are keyed by Android's `CodeTheme` slot as Flipcash resolves it (`textMedium`,
  `background`, `chat.outgoingBubble.background`), with the iOS constant in `ios.symbol`. An iOS
  style or color that no Android slot carries sits in the group's `noAndroidName` map, keyed by its
  iOS name (`appTextBody`, `actionSecondary`). `ChatStyle.body` is one of these, and stands for three
  constants (`bodySize`, `bodyWeight`, `bodyLineHeight`). Where a decision row has Android add a
  slot for one, `androidName` gives the slot's name, and the token stays `missing` until it exists.

A shared name doesn't make a pair. A type or color token joins the two sides only where both draw it
on the same surface, and each side's `useSite` cites that surface. Some names mean different things
on each side. Android's `action` is the gray fill of the bill's pill buttons, and iOS's fills the
filled button style, so the two stay apart. iOS's `textTertiary` pairs with Android's `textPlaceholder`, not with
Android's `textTertiary`.

### What a token says

| Status | Meaning |
|---|---|
| `agreed` | Android ships `value` too. |
| `drift` | Android has a constant for this and it differs. Its value sits in `android.value`, and `differs` names the fields. |
| `missing` | Android has the surface but no constant for this, such as the press scale. Every `noAndroidName` entry is `missing`. |
| `ios-only` | Only iOS has the surface, such as the tray. |
| `android-only` | An Android type or color slot with no iOS counterpart. It has no `value`, since iOS ships none; Android's sits in `android.value`. |
| `paired` | Haptics only: both apps fire on this event today, each with its own API. |

`drift` and `missing` are Android work, and the conformance test below sets the order a drift
closes in. A change to an iOS value lands with its token edit, and with a decision row when it
changes the feel.

- **Springs** are a duration in seconds and a bounce from 0 up to 1, the form SwiftUI's
  `.spring(duration:bounce:)` takes. Compose converts with `dampingRatio = 1 - bounce` and
  `stiffness = (2π / duration)²` at mass 1, the formula `ChatAnimations.kt` uses. Android refs also
  keep `asWritten`, the damping ratio and stiffness as the code spells them. Compare springs as
  duration and bounce, within the file's `tolerance`.
- **Timings** are a duration and the name of an easing curve from the file's `easing` table. Tests
  match the name. The bezier points are there for reference.
- **Type styles** are a size and the weight iOS renders, after `FontBook.appWeight` maps `.bold` to
  Semibold. Line height is part of `value` only where iOS sets one. Elsewhere iOS leaves it to the
  face, and Android's line height is recorded in `android.lineHeight` without being compared.
  Android's test compares the weight its code declares. `android.renderedWeight` records the face
  that draws, since Avenir draws Bold with its Demi face. Android sources cite `codeTypography` in
  `ui/theme`'s `Type.kt`, with the `screenTitle` override from `FlipcashDesignSystem.kt`.
- **Colors** are `#RRGGBBAA` in sRGB, from iOS's dark appearance, since Android ships dark only.
  iOS's light value sits in `ios.light` and isn't compared. Red, green and blue compare exactly, and
  alpha within `tolerance.alpha` steps of 1/255. Android sources cite `FlipcashDesignSystem.kt`,
  where Flipcash sets its slots, rather than the `ui/theme` defaults it replaces.
- **Haptics** are named events (`press`, `release`, `commit`, `failure`, `reject`, `tick`,
  `arrival`, `threshold`), each with the feedback each app fires and the call sites.
- **Reduced motion**: every spring, timing, delay and scale has a `reducedMotion` stand-in, whose
  `kind` is a key of `reducedMotionKinds`. `basis: implemented` cites the iOS code that branches on
  Reduce Motion for that token. `derived` means neither app builds it yet, so the stand-in comes
  from motion lens rule 15. `reducedMotionSignal` says what turns the stand-ins on: on Android, an
  animator duration scale of 0. Compose finishes every animation on its first frame under that
  scale, so a stand-in has to run under its own `MotionDurationScale` of 1.
- **`androidExtras`** lists Android constants with no iOS token, with what iOS does on that surface
  instead. A `drift` entry has a decision and a `target`, an iOS token or a plain value, that
  Android changes the constant to. The jump-to-bottom button's entries target `ChatMotion.reflow`
  with no scale. An `open` entry, such as the badge's springs, has no decision yet.

### How the apps use it

Each app pins a commit of this repo and copies `tokens/design-tokens.json` into its test resources,
with the commit recorded beside the copy. Updating the pin is a reviewed change in the app repo, the
same way a protocol package version moves. Nothing reads the file at build time yet. Generating the
apps' constants from it can come later.

### The conformance test

Each app gets one test that loads its copy of the file and walks a table mapping each token to one
of the app's own constants. On iOS it fits in `FlipcashTests` beside the chat tests, and on Android
in a host-side unit test. The platform PRs settle exactly where.

The test finds its constant through the group's `keyedBy`. iOS looks a token up by its key in the
motion and haptic groups, and by `ios.symbol` in type and color. Android uses `android.symbol` for
motion and the key for type and color.

- **iOS** checks every token that has an iOS constant against `value`, within `tolerance`, and skips
  `android-only`.
- **Android**, per status:
  - `agreed`: the constant, converted to duration and bounce for a spring, equals `value`.
  - `drift`: the constant equals `android.value`. This keeps the file true to the code. To close a
    drift, a PR here moves the token to `agreed` first. The Android PR then changes the constant
    and moves its pinned copy to that commit, so the test sees both in one change.
  - `missing`: the test keeps a list of the keys it expects to be missing. It fails when the file
    has a `missing` token the list lacks, and when a listed key is no longer `missing`, so a gap
    can't open or close unnoticed.
  - `android-only`: the slot equals `android.value`, as for a drift.
  - `ios-only`: skipped.
  - `androidExtras`: a `drift` entry's constant equals its `value` until the fix, as for a token
    drift. The fix removes the entry here first, then the Android PR changes the constant. An
    `open` entry isn't compared.
- `paired` haptics: the helper for the event fires the listed feedback, where the test can observe
  it.
- `reducedMotion`: iOS checks the `basis: implemented` stand-ins, since each cites its code. Android
  checks none until its code reads `reducedMotionSignal`, and neither app checks a `derived` one.

The table has to cover the file both ways. A token the platform should check with no table entry
fails, and so does a table entry with no token. A new constant then needs a token before the test
passes.

## Changing the standard

Open a PR here. CODEOWNERS sends it to Aiden. A rule's code form changes in the app repo's
`implementation.md`, in a PR there.
