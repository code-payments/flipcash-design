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
| `tokens/` | The motion, type, color, layout, icon, bleed and haptic values both apps test themselves against, and the schema that checks the file |

## App repos

The standard says what to build. Each app keeps its own record of how:

- `.claude/docs/design/components.md`: the component catalog, with each component's code name.
- `.claude/docs/design/implementation.md`: the code forms for each lens rule, and the folders,
  commands and off-limits paths the agents need.

When the plugin runs inside an app repo, the skills and agents read both files. Without them,
`design-spec` and `critique` work from the Figma library alone, and the surveyor, carpenter and
walkthrough stop. The iOS repo has both files. Android's design-docs PR (01 in the Android redesign
plan) adds both; until it lands, Android has only `docs/architecture/07-design-system.md`, which
describes the UI modules, not each component, and the code-facing agents can't work there.

## Design tokens

`tokens/design-tokens.json` holds the values that have to match across the two apps: springs,
timings, delays, scales, type styles, colors in both appearances, layout metrics, the icon set, the
bleed constants and haptic events. `tokens/design-tokens.schema.json` (JSON Schema 2020-12) checks
its shape. Each token cites the source line it was read from, at the commits listed under `sources`.
`sources.iosHandoff`, the top of the iOS redesign stack, is the commit for the light values and the
chat, metrics, icons and bleed groups.

Values follow iOS. Most calls in `docs/design-decisions.md` were made on the iOS app, so a token's
`value` is what iOS ships, and where Android differs, Android changes. The exception is a value a
decision keeps per platform, such as the button heights: Android's sits in `android.value`, or
`android.rule` where no fixed value fits. A token tied to a decision row carries the row's date in
`decision`.

Names depend on the group. The top-level `keyedBy` map says which platform names each one:

- **Motion and haptics** are keyed by the iOS constant (`ChatMotion.corner`,
  `Metrics.buttonPressScale`). Haptics are keyed by event, since iOS names no event constants.
- **Type and color** are keyed by Android's `CodeTheme` slot as Flipcash resolves it (`textMedium`,
  `background`, `chat.outgoingBubble.background`), with the iOS constant in `ios.symbol`. An iOS
  style or color that no Android slot carries sits in the group's `noAndroidName` map, keyed by its
  iOS name (`appTextBody`, `actionSecondary`). `ChatStyle.body` is one of these, and stands for three
  constants (`bodySize`, `bodyWeight`, `bodyLineHeight`). Where a decision row has Android add a
  slot for one, `androidName` gives the slot's name, and the token stays `missing` until it exists.
- **Chat, metrics, icons and bleed** are keyed by the iOS constant as `Type.member`
  (`ChatStyle.cardWidth`, `Metrics.buttonHeight`, `ListRowMetrics.margin`,
  `BleedSettings.saturation`). A metric iOS keeps no constant for is keyed by the type that draws it
  (`TextLinkButtonStyle.height`, `View.bottomEdgePadding`) and marked `compared` (below). Icons are
  keyed by iOS's `Icon` case, and each value is the case's `rawValue` exactly as iOS declares it
  (`central/Airplane`).

A shared name doesn't make a pair. A type or color token joins the two sides only where both draw it
on the same surface, and each side's `useSite` cites that surface. Android is taking iOS's color role
names (decision 2026-12-03), and until it has, some names mean different things on each side.
A paired slot whose Android name differs carries the iOS name in `androidName` (`divider` becomes
`rowSeparator`, `background` becomes `backgroundMain`), and Android's colour-foundation PR (02)
renames it; the token keeps its key and status until then. Android's `action` is the gray fill of
the bill's pill buttons, and iOS's fills the filled button style; Android renames its slot to
`billPill` (its `androidName`) so iOS's role can take the name. iOS's `textTertiary` pairs with
Android's `textPlaceholder`, not with Android's `textTertiary`.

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
  `typography.tabularDigits` lists the styles Android sets tabular figures on.
- **Colors** are `#RRGGBBAA` in sRGB. `value` is iOS's dark appearance and `light` its light one,
  and both are compared unless the token's `compared` narrows it. Red, green and blue compare
  exactly, and alpha within `tolerance.alpha` steps of 1/255. Android sources cite
  `FlipcashDesignSystem.kt`, where Flipcash sets its slots, rather than the `ui/theme` defaults it
  replaces. `colors.stayDark` lists the surfaces drawn dark in either appearance, and
  `colors.m3Roles` maps Material 3 color-scheme roles to an Android slot (`slot`, a `colors.slots`
  key) or an iOS role Android adds (`role`, a `colors.noAndroidName` key), with the opaque surface
  containers flattened over `background`. `primary` is the `role` `action`, iOS's primary fill, not
  the bill-pill slot that becomes `billPill`.
- **Chat, metrics and bleed** values are numbers (lengths in points on iOS and dp on Android), flags,
  or lists such as a range. `light` holds a light-appearance value where it differs. They carry no
  status.
- **Icons** map each iOS `Icon` case to its `rawValue`, the asset's path in FlipcashUI's catalog
  (`central/<Name>`). Android has no Central set yet; its central-icons PR (03) adds one as
  `ic_central_<snake_case>` drawables behind a `CentralIcon` enum with iOS's case names.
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
motion, haptic, chat, metrics, icons and bleed groups, and by `ios.symbol` in type and color. Android
uses `android.symbol` for motion and the key for type and color.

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
- Colors in the light appearance: Android has no light scheme until its colour-foundation PR, so
  until then its test compares `value` only.
- Chat, metrics, icons and bleed: iOS checks each token against its constant, and for icons that
  `Icon(rawValue:)` gives the keyed case. Android checks a token against `android.value` where
  there is one and `value` otherwise, from the PR that adds its constant; until then the key sits
  in the test's expected-missing list. `android.rule` isn't compared. For icons, from its
  central-icons PR, Android checks that `CentralIcon` has each keyed case.
- `compared` overrides the rules above for one token, per platform, and `reason` says why. `false`
  means that platform's test has no constant to look the token up by (a private type, a literal, or a
  value another token's constant already covers), so it skips the token and keeps no table entry or
  expected-missing key for it. A list names the appearances a color is compared in:
  `ChatStyle.sentText` is `["light"]` on iOS, whose dark value is Display P3 and has no exact sRGB
  form. A platform `compared` leaves out follows its group's rule.

The table has to cover the file both ways. A token the platform should check (one `compared`
doesn't mark `false` for it) with no table entry fails, and so does a table entry with no token. A
new constant then needs a token before the test passes.

## Changing the standard

Open a PR here. CODEOWNERS sends it to Aiden. A rule's code form changes in the app repo's
`implementation.md`, in a PR there.
