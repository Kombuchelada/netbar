# How Netbar is built

Netbar is built by directing AI coding agents. The maintainer decides what Netbar should do,
sets the requirements, checks the results on a real Mac, and ships the releases. Agents
([Claude Code](https://claude.com/claude-code)) write the code, the docs and the pull
requests. Commits carry a `Co-Authored-By: Claude` trailer and PRs end with "Generated with
Claude Code", because that's how the work gets done.

Netbar is small, so this page is short. [Glowbar's version of this
page](https://github.com/Kombuchelada/glowbar/blob/main/docs/HOW_IT_WAS_BUILT.md) shows the same
workflow on a larger project, with hardware in the loop.

## The loop

### 1. A spec, written as an issue

Netbar 1.0.0 landed as one commit, and the release work after it went straight to PRs
([#1](https://github.com/Kombuchelada/netbar/pull/1),
[#2](https://github.com/Kombuchelada/netbar/pull/2)). Since then each piece of work starts as a
GitHub issue that an agent can carry out without asking. The maintainer's request comes first,
in their own words, and an agent writes the rest of the spec around it:

- **Request:** the maintainer's words, quoted.
- **What's there now:** the current behaviour and the files involved.
- **Acceptance criteria:** checkboxes the PR has to tick.
- **Testing decisions:** which contract is tested, at what boundary, and how.
- **Out of scope:** what not to touch.

[#3](https://github.com/Kombuchelada/netbar/issues/3) is a good example. Before any code
exists, it names the logic worth pinning (how a path becomes Ethernet, Wi-Fi, other or
offline, and how the menu's first line reads), why none of it can be tested today, and the
seam that fixes that.

### 2. Agents implement in isolated worktrees

For each spec, an orchestrator agent reads the issue, splits it into tickets if it's big enough
to need them, and opens a branch and a draft PR. Implementer agents each work in their own git
worktree and branch. Code changes go test first: a failing test through the public interface,
then the code that makes it pass. A merger agent brings their branches together on the PR branch.

Separate worktrees let several specs run at once. [#3](https://github.com/Kombuchelada/netbar/issues/3),
[#4](https://github.com/Kombuchelada/netbar/issues/4),
[#5](https://github.com/Kombuchelada/netbar/issues/5) and
[#6](https://github.com/Kombuchelada/netbar/issues/6) run side by side. Each spec says what it
owns and what's out of scope, so their PRs don't step on each other.

### 3. Review passes

Before a PR leaves draft, fresh agents that didn't write it review it:

- **Code review**, against the repo's conventions in [AGENTS.md](../AGENTS.md) and against the
  spec's acceptance criteria.
- **Test review:** does each new test prove a contract from the spec, fail for the right
  reason, and run fast? Tests that only restate the code are cut.

One more agent fixes the findings that are in scope. Findings that would change the scope, or
that need judgement, go into the PR description as open questions for the maintainer.

### 4. CI as the guardrail

Every push to `main` and every PR builds on a GitHub Actions macOS runner, and
[#1](https://github.com/Kombuchelada/netbar/pull/1) and
[#2](https://github.com/Kombuchelada/netbar/pull/2) were merged with that check green. Today
the check is `swift build` alone. [#3](https://github.com/Kombuchelada/netbar/issues/3) is
adding tests and a coverage figure, and [#4](https://github.com/Kombuchelada/netbar/issues/4)
is adding format and workflow linting, a universal packaging check, and a tag-triggered release
workflow.

### 5. Evidence in every PR

A PR says what changed, how it was tested, and what wasn't checked:

- [#1](https://github.com/Kombuchelada/netbar/pull/1), notarization: the build is universal and
  signed with the hardened runtime, Apple accepted it, `spctl` reports a notarized Developer
  ID, and the build launched and quit cleanly on an Intel MacBook Pro. It says plainly that
  this only showed the app runs: nobody looked at the icon it drew.
- [#2](https://github.com/Kombuchelada/netbar/pull/2), the installer: built from the published
  v1.0.1 app so the payload is byte-for-byte the release's, notarized, then installed through
  Installer from a copy marked as downloaded, with no Gatekeeper warning and the app started
  for the console user.

### 6. Release discipline

A release is a version bump in `Resources/Info.plist`, a notarized zip and package from
`scripts/build-app.sh --notarize --pkg`, both attached to a GitHub release, and a cask update
in [Kombuchelada/homebrew-tap](https://github.com/Kombuchelada/homebrew-tap) with the `sha256`
of the zip that was uploaded. [#1](https://github.com/Kombuchelada/netbar/pull/1) kept the
notarized v1.0.1 zip in a draft release until the PR merged.
[ADR 0004](adr/0004-signed-notarized-distribution.md) has the reasons. Today this runs on the
maintainer's laptop. [#4](https://github.com/Kombuchelada/netbar/issues/4) is moving it into a
workflow triggered by a version tag.

## What the maintainer owns

- **Choosing the problem.** A MacBook keeps Wi-Fi connected when Ethernet is plugged in, so the
  Wi-Fi icon can't tell you which one carries your traffic. Netbar answers that and nothing
  else.
- **Judgement.** What's in scope and which trade-offs to make: the default path rather than
  interface status ([ADR 0001](adr/0001-nwpathmonitor.md)), Ethernet before Wi-Fi and one
  "other" state ([ADR 0002](adr/0002-classification-order.md)), one small file with no
  dependencies ([ADR 0003](adr/0003-one-small-appkit-app.md)), and three ways to install
  ([ADR 0004](adr/0004-signed-notarized-distribution.md)). The maintainer merges every PR.
- **Verifying on a real Mac.** The agents behind #1 and #2 launched and installed their
  builds to prove they ran. Under [AGENTS.md](../AGENTS.md), agents now leave the running app
  alone: no launching it, no installing over the maintainer's copy. Whether the icon follows a cable being plugged in or pulled
  out, and how it looks in the menu bar, is the maintainer's check on real hardware.
- **Release and signing.** The Developer ID certificates, notarization, the Homebrew tap, and
  the decision to publish.
- **The rules.** [AGENTS.md](../AGENTS.md), and the [design records](adr/README.md) that keep
  agents from undoing a deliberate choice.

## Worked examples

The maintainer had an agent review Glowbar, picked the items worth doing there (see
[Glowbar's worked examples](https://github.com/Kombuchelada/glowbar/blob/main/docs/HOW_IT_WAS_BUILT.md#worked-examples)),
then asked for the same on Netbar. Each item became a spec, to be closed by its own PR. A PR
marked "pending" hasn't opened yet; GitHub lists it on the issue once it does.

| Issue | What it asked for | PR |
| --- | --- | --- |
| [#3](https://github.com/Kombuchelada/netbar/issues/3) | A testable `NetbarKit` library, tests, and coverage in CI | [#8](https://github.com/Kombuchelada/netbar/pull/8) |
| [#4](https://github.com/Kombuchelada/netbar/issues/4) | Lint and packaging checks, a tag-driven release workflow, and a transparent icon | pending ([on the issue](https://github.com/Kombuchelada/netbar/issues/4)) |
| [#5](https://github.com/Kombuchelada/netbar/issues/5) | The design records, this page, and AGENTS.md | [#7](https://github.com/Kombuchelada/netbar/pull/7) |
| [#6](https://github.com/Kombuchelada/netbar/issues/6) | A project site for search, a social preview, and an Ethernet-vs-Wi-Fi post | pending ([on the issue](https://github.com/Kombuchelada/netbar/issues/6)) |

## Why it works

The spec and the PR are the record. Anyone can read why a change was made, what it was checked
against, and what was left open. Agents do the typing, the test-writing and the first reviews.
The maintainer's time goes to the things agents can't do: deciding what's worth building, and
looking at the menu bar.
