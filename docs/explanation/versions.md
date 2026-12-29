# How Cutter picks a version

You write down what changed, and Cutter works out what to call it. This page is about how, and why the rules are what they are.

## You say it in the changelog

A version number tells the people who depend on you whether they can take a version without looking. Only somebody who understands a change can know that, so Cutter doesn't guess it from your code or from your commit messages. It reads what you wrote for your users anyway, in the changelog:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
## [Unreleased]

### Added

- `invoice export` writes a CSV file.

### Changed

- **Breaking:** `invoice total` rounds to cents, where it kept every digit before.
```
<!-- SPDX-SnippetEnd -->

The headings are the six of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Cutter adds one thing to them, the marker `**Breaking:**` at the start of an entry. Everything under `### Removed` breaks something too, marker or not.

Then it follows [Semantic Versioning](https://semver.org/). Cutter goes by the most serious entry:

| Your last release | An entry is breaking | Something is added, changed, or deprecated | Only fixes |
| - | - | - | - |
| 0.4.1 | 0.5.0 | 0.4.2 | 0.4.2 |
| 1.4.1 | 2.0.0 | 1.5.0 | 1.4.2 |

A project's first release is 0.1.0.

Try it: with the example, what comes after 0.4.1, and what after 1.4.1? One entry is marked as breaking, so it's 0.5.0 and 2.0.0. Without the marker, it would be 0.4.2 and 1.5.0, and everyone who allows those would get a change that breaks their code. That is why the marker matters more than anything else you write there.

## Before 1.0.0, and after

Semantic Versioning lets anything change below 1.0.0. Cutter still keeps breaking changes apart there: they raise the middle number, and nothing else does. Somebody who allows `~> 0.4.0` gets your fixes and additions, and none of your breaks.

From 1.0.0 on, there is a number for each. So people can tell an addition from a fix, and can allow both with `~> 1.4`.

## 1.0.0 is yours

No entry calls for 1.0.0. After 0.9.2, even a breaking change gives 0.10.0. The step to 1.0.0 isn't about what changed. With it, you tell people that you'll keep your promises from here on, and only a person can do that.

When is it time? Semantic Versioning [answers](https://semver.org/#how-do-i-know-when-to-release-100) that a project which people use in production should probably be at 1.0.0 already, and so should one whose maintainers worry about breaking things for them. The number doesn't say that the work is finished.

You can take as long as you like to decide. Your changes don't wait for it: they go under `## [Unreleased]` as ever, and Cutter releases them as 0.x versions. So don't write 1.0.0 anywhere ahead of time. Cutter never lowers a version number, and would release nothing from a trunk that has a higher one than the next release. The day you decide, you write 1.0.0 and release it, in one push: [Release 1.0.0](../how-to/release-1.0.md).

## Betas of a major version

Some projects want people to try 2.0.0 before it is final. With [a setting](../reference/settings.md#breaking), a breaking change after 1.4.0 releases 2.0.0-beta.1 instead, then 2.0.0-beta.2, and so on.

A beta is a look at a release, and not the release itself. So its changes stay under `## [Unreleased]`, `stable` doesn't move, and 2.0.0's notes list everything since 1.4.0. When you take the setting out, Cutter releases 2.0.0: [Let people try a major version first](../how-to/release-major-version.md).

## A tag is used once

Cutter counts on from your highest tag. Since somebody may have fetched it, a tag never moves, and its version is never given out again, even if you delete the release. If 0.4.1 turns out to be wrong, the answer is 0.4.2.

Cutter tags a commit only after its tests pass. So when an attempt at 0.4.1 fails, the number is still free, and the next attempt is 0.4.1 again.

With 1.0.0, the tag comes before the tests, since [you push it with its commit](releases.md#only-a-person-releases-100). If they fail, Cutter publishes nothing and leaves the tag alone. That is the one tag to delete and make again, and it is yours to delete: [If 1.0.0 doesn't come out](../how-to/release-1.0.md#if-100-doesnt-come-out).

## An entry in the wrong place

There is one way for an entry to go astray. You write it under `## [Unreleased]`, and while you work, Cutter gives that section the heading of a release. When you then rebase or merge, git may put your entry below the new heading, without a conflict:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
## [Unreleased]

## [0.4.0] - 2026-11-28

### Fixed

- `invoice void` no longer fails on an invoice with no lines.
<!-- Wrong: 0.4.0 doesn't have this fix. -->
- `invoice send` retries when the mail server is busy.
```
<!-- SPDX-SnippetEnd -->

Cutter compares the section with what it released. If the commit that added the entry also changed code, Cutter takes it for a new change, and releases it with the right number. If the commit changed only documentation, it may be a note that you added on purpose, so Cutter files an issue and lets you say.

After you rebase, look where your entry went.

## What Cutter doesn't judge

Cutter goes by your changelog. It can't tell that an entry should have been marked as breaking, or that a change has no entry. When a wrong number does get out, [Fix a release that broke compatibility](../how-to/fix-a-breaking-release.md) shows the way back.
