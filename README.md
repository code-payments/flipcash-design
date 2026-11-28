# flipcash-design

The Flipcash House Standard as a Claude Code plugin: the design standard, the decision log, the Figma
Screen Kit and three review lenses, plus the skills and agents that use them. Designers use it to
build Figma screens from the published library. iOS and Android engineers use it in their app repos
to review UI changes against the same rules.

Aiden owns the standard. Taste calls are his.

## Install

```
/plugin marketplace add code-payments/flipcash-design
/plugin install flipcash-design@flipcash-design
```

Adding the marketplace clones this repo, so you need read access to it on GitHub. To pick up changes,
run `/plugin marketplace update flipcash-design`, then update the plugin from the **Installed** tab in
`/plugin` or with `claude plugin update flipcash-design@flipcash-design`.

### Designers: Figma

The Figma work goes through the Figma MCP server and Figma's skills (`figma:figma-use`,
`figma:figma-design-to-code`). Both come with Figma's plugin:

```
/plugin install figma@claude-plugins-official
```

Then run `/mcp` and authenticate the `figma` server. Your Figma account needs access to the
**Components – Flipcash** library; `docs/figma-screens.md` gives its file and page ids.

## What's in it

| Path | What it is |
|---|---|
| `docs/design-standard.md` | What Flipcash is, the principles, the patterns, the motion vocabulary |
| `docs/design-decisions.md` | Settled calls, dated, each with its reason |
| `docs/figma-screens.md` | The Screen Kit: how every Figma screen is built |
| `docs/lenses/` | Layout and hierarchy, motion, states and copy: numbered rules a review cites |
| `skills/design-spec` | `/flipcash-design:design-spec`: a product idea to a Figma spec in the house's materials |
| `skills/critique` | `/flipcash-design:critique`: review a PR, branch, screen or Figma frame against the standard |
| `skills/walkthrough` | `/flipcash-design:walkthrough`: a punch list of what drifted since the last walkthrough |
| `agents/` | `design-critic` judges, `design-surveyor` maps code, `design-carpenter` makes one scoped change |
| `tokens/` | The motion, type and haptic values both apps test themselves against, and the schema that checks the file |

## App repos

The standard says what to build. Each app keeps its own record of how:

- `.claude/docs/design/components.md`: the component catalog, with each component's code name.
- `.claude/docs/design/implementation.md`: the code forms for each lens rule, and the folders,
  commands and off-limits paths the agents need.

When the plugin runs inside an app repo, the skills and agents read both files. Without them,
`design-spec` and `critique` work from the Figma library alone, and the surveyor, carpenter and
walkthrough stop. The iOS repo has both files. Android has neither yet (its
`docs/architecture/07-design-system.md` describes the UI modules, not each component) and needs
its own catalog and notes before the code-facing agents can work there.

## Design tokens

`tokens/design-tokens.json` holds the values that have to match across the two apps: springs,
timings, delays, scales, type styles and haptic events. `tokens/design-tokens.schema.json` (JSON
Schema 2020-12) checks its shape. Each token names its iOS and Android constant and the source line
it was read from, at the commits listed under `sources`.

### What a token says

Every token has a `status`:

| Status | Meaning |
|---|---|
| `agreed` | Both apps ship the same value, held in the token's `value`. |
| `unresolved` | The apps differ, or one has no constant for a surface both have. Each side keeps its own `value`, and `differs` names the fields that disagree. |
| `ios-only` | Only iOS has the surface, such as the tray. |
| `paired` | Haptics only: both apps fire on this event today, each with its own API. Whether the two feel alike is a separate call. |

An `unresolved` token is a decision waiting to be made. Recording it in `docs/design-decisions.md`
and setting the token to `agreed` belong in the same PR.

- **Springs** are a duration in seconds and a bounce from 0 up to 1, the form SwiftUI's
  `.spring(duration:bounce:)` takes. Compose converts with `dampingRatio = 1 - bounce` and
  `stiffness = (2π / duration)²` at mass 1, the formula `ChatAnimations.kt` uses. Android tokens
  also keep `asWritten`, the damping ratio and stiffness as the code spells them. Compare springs as
  duration and bounce, within the file's `tolerance`.
- **Timings** are a duration and the name of an easing curve from the file's `easing` table. Tests
  match the name. The bezier points are there for reference.
- **Type styles** record a size, a line height (`null` where the platform leaves it to the face),
  the weight the code declares, and the weight that draws. Tests compare `declaredWeight`. On
  Android today, Avenir draws Bold with its Demi face, so `renderedWeight` shows where the two
  coincide by accident.
- **Haptics** are named events (`press`, `release`, `commit`, `failure`, `reject`, `tick`,
  `arrival`, `threshold`), each with the feedback each app fires and the call sites.
- **Reduced motion**: every spring, timing, delay and scale has a `reducedMotion` stand-in, whose
  `kind` is a key of `reducedMotionKinds`. `basis: implemented` cites the shipping code. `derived`
  comes from motion lens rule 15 and is built nowhere yet.

### How the apps use it

Each app pins a commit of this repo and copies `tokens/design-tokens.json` into its test resources,
with the commit recorded beside the copy. Updating the pin is a reviewed change in the app repo, the
same way a protocol package version moves. Nothing reads the file at build time yet. Generating the
apps' constants from it can come later, once the values settle.

### The conformance test

Each app gets one test that loads its copy of the file and walks a table mapping token keys to the
app's own constants. On iOS it fits in `FlipcashTests` beside the chat tests, and on Android in a
host-side unit test. The platform PRs settle exactly where. For each token that has a ref for that
platform:

- `agreed`: the constant equals `value`, within `tolerance`. Android converts its spring to
  duration and bounce first.
- `unresolved`: the constant equals that platform's own `value`. This keeps the file true to the
  code. When a decision moves the token to `agreed`, the app that changes fails its test until its
  code follows.
- `ios-only`: the iOS test checks it and the Android test skips it.
- `paired` haptics: the helper for the event fires the listed feedback, where the test can observe
  it.
- `reducedMotion`: only `basis: implemented` stand-ins are checked.

The table has to cover the file both ways. A token with a ref for that platform and no table entry
fails, and so does a table entry with no token. A new constant then needs a token before the test
passes.

## Changing the standard

Open a PR here. CODEOWNERS sends it to Aiden. A rule's code form changes in the app repo's
`implementation.md`, in a PR there.
