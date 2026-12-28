# How Cutter picks a version

Cutter reads your changelog to decide which version a release gets. You write entries under `## [Unreleased]` as you work, in the form [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) describes, and from the kinds of entries there, Cutter works out whether the next release raises the major, minor, or patch number of a [Semantic Versioning](https://semver.org/) version.

This page explains the rules and why they are shaped this way. The release workflow's inputs and the messages a run stops with are in [the release workflow's reference](../reference/release.md).

## What Cutter reads

Keep a Changelog sorts each entry under one of six headings: `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`, and `### Security`. Cutter reads those headings under `## [Unreleased]` at the commit you release, and one marker that Cutter adds: an entry that starts with `**Breaking:**` breaks something a user relies on.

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

### Fixed

- `invoice void` no longer fails on an invoice with no lines.
```
<!-- SPDX-SnippetEnd -->

Every entry under `### Removed` counts as breaking, with or without the marker, since taking something away breaks whoever used it.

The marker goes at the start of the entry, in bold, with the colon inside the bold. Cutter doesn't count a marker anywhere else:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
### Changed

<!-- Wrong: Cutter reads this entry as not breaking. -->
- `invoice total` rounds to cents. **Breaking:** it kept every digit before.

<!-- Right. -->
- **Breaking:** `invoice total` rounds to cents, where it kept every digit before.
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> A breaking change with no marker, under any heading but `### Removed`, gets a minor or patch version, which by Semantic Versioning says nothing broke. Your users' version constraints then let them install it, and their code breaks. Mark every breaking entry.

An entry is a list item at the start of a line, with the lines Markdown counts as part of it: indented lines, such as a nested list, and text right after one of its lines. The section runs to the next heading of level 1 or 2, such as `## [0.3.2] - 2026-11-02`. Cutter skips other text under `## [Unreleased]`, such as a paragraph or a link's definition, so write each change as an entry. It also skips every line of an HTML comment, from the line that opens `<!--` to the line that closes `-->`, and of a fenced code block, so a list item in either is no entry. A run for a tag stops when a `###` heading under `## [Unreleased]` isn't one of the six, such as `### Breaking`, or when an entry comes before the first of them, since Cutter can't tell what such an entry changes. The messages are in [Why a run stops](../reference/release.md#why-a-run-stops).

## The rules

The version a release gets depends on the last release's version and on the entries listed since it:

| The last release | An entry is breaking | Otherwise, an entry is under Added, Changed, or Deprecated | Otherwise |
| - | - | - | - |
| `0.X.Y` | `0.(X+1).0` | `0.X.(Y+1)` | `0.X.(Y+1)` |
| `X.Y.Z`, from 1.0.0 on | `(X+1).0.0` | `X.(Y+1).0` | `X.Y.(Z+1)` |

With no release before it, a project's first release is `0.1.0`.

### The release before it

The release before a tagged commit is the highest version among the tags named `v` plus a version on commits that come before it in its history. A tag on the tagged commit itself doesn't count, so a tag pushed again with the right version, on the same commit, follows the same release as the wrong one would have.

In a repository of several packages, each package's tags are its tag prefix, `v`, and a version, such as `invoice/v0.3.2`, and only its tags count for it: a release of another package, such as `receipt/v1.2.0`, says nothing of the release before `invoice/v0.4.0` ([`packages`](../reference/release.md#packages)).

For the version, a tag counts whether or not GitHub has a release of it. A tag never moves, so once a run for `v0.4.0` stops, by a failed job or a wrong version, `0.4.0` is used up: the next release after it is `0.4.1` or `0.5.0`, and you don't have to delete the tag to go on.

A release branch, such as `release/0.11`, releases patches alone, so there the changes that a tag listed count as part of its version, release or no release, as long as that version could have had them. Say you deleted the GitHub release of `v0.11.0`, which had a breaking change after `0.10.3`, where [the rules](#the-rules) give a breaking change the version `0.11.0`. The next fix on the branch still releases as `0.11.1`, and its notes list what `v0.11.0` listed too.

A change that calls for a higher version than the tag's doesn't count as part of it. Say someone tags `v1.0.1` on a commit of `release/1.0` that adds a breaking entry after `v1.0.0`. The run for the tag stops, since the entry calls for `2.0.0`, and the tag uses `1.0.1` up. The entry still calls for `2.0.0`, so the branch doesn't release a patch until you revert the change there. The next fix then releases as `1.0.2`. The same holds for a breaking entry in `v0.11.1` after `v0.11.0`, which calls for `0.12.0`, and for an entry under `### Added` in `v1.0.1`, which calls for `1.1.0`.

A run for the branch and a run for a tag of a patch on it count this way, also for a commit that trunk has too. For a version that the changelog has a heading for, such as `## [0.11.0]`, all the changes count as part of it, since Cutter writes that heading only for a release.

For what's new, only a published release counts. Cutter takes the highest such tag that GitHub has a release of, and counts the entries under `## [Unreleased]` at the tagged commit in one of two ways:

- When the changelog at the tagged commit has a `## [X.Y.Z]` heading for that release, with or without a date, Cutter has already moved that release's entries under it, so every entry under `## [Unreleased]` is new. An entry with the same text as one that release listed, such as "Update dependencies.", is new again.
- Otherwise, the tagged commit comes before Cutter's record of that release. Cutter takes away, one for one, the entries that the changelog listed under `## [Unreleased]` at that release's commit, and the rest are new. When the tagged commit has two entries of one text and that release's commit had one, one is new. Whether an entry reworded since that release is new depends on what else the commits that reworded it changed: [An entry reworded after its release](#an-entry-reworded-after-its-release). An entry whose change rose is new: one that gained the `**Breaking:**` marker, or moved under a heading whose change is higher, such as from `### Fixed` to `### Changed`, with its words changed or not. The next release calls for the version its change does.

In both, an entry that a commit since that release added under a dated section can be new too: [An entry added under a dated section](#an-entry-added-under-a-dated-section).

So when a run for `v0.4.0` stops, the release after it still lists the entries `v0.4.0` would have. With no published release before it, every entry is new.

Take the example changelog. Because of its `**Breaking:**` entry, the release after `0.3.2` is `0.4.0`, and the release after `1.3.2` is `2.0.0`. Without that entry, the `### Added` entry would make them `0.3.3` and `1.4.0`.

Try it: in the example, which version follows `1.3.2` if only the `### Fixed` entry were there? It's `1.3.3`, because a fix that breaks nothing and adds nothing is a patch.

### An entry reworded after its release

Until Cutter records a release, its entries are still under `## [Unreleased]`, and a commit may change one. Cutter tells by the commit's other files whether the entry says the same thing in better words or states a change the release doesn't have:

- **A commit that changes documentation alone** rewords the entry. The entry is still that release's, and the run's summary says so. Documentation is the changelog, and the Markdown files (`.md` or `.markdown`) that are a `README`, a `CHANGELOG`, or in a folder named `doc` or `docs`. Cutter goes by their paths, so a `README.md` or a `docs` page that your project ships counts too.
- **Any other commit** states a new change. The entry stays under `## [Unreleased]`, and the next release lists it. When you move a pin again and change its entry from `acme/tools 0.22.12, from 0.21.0` to `acme/tools 0.22.13, from 0.21.0`, the next release lists the entry for 0.22.13.

Cutter follows the first parents of the branch and takes a merge as one commit, with everything it brings in. So a pull request that changes code and an entry states a new change, whichever of its commits has the entry. A rewording on the merged side of a merge, one that a `git pull` made included, counts as a new change too when the merge brings code with it.

An entry is new, too, when Cutter can't tell whether a commit of documentation reworded it: when the commit adds another entry right beside it, rewords it together with an entry beside it that you added after the release, rewords it and moves it elsewhere, or comes among more than 100 commits after the release.

To reword a released entry without releasing it again, commit the new words with no change to any file but the changelog and other documentation, and in that commit, leave alone the entries you added since the release.

To state a change you made after the release, write a new entry for it, in words no released entry has, and leave the released entry as it is. These lose the new statement:

- **A commit of documentation that extends a released entry** to describe the change, puts a wholly new entry where the released one stood, or merges two released entries into one that says something new. Cutter can't tell this from a rewording, so the entry leaves `## [Unreleased]` with the release's entries. The record step warns you to add it again.
- **A released entry's old words used again,** as when you reword "Update dependencies." and later add "Update dependencies." for another update. Cutter takes the entry with the old words for the released one and takes it out, with no warning.

### An entry added under a dated section

When you rebase or merge a commit over the one in which Cutter dated a release, git can put your entry into the dated section with no conflict, because the lines you added it beside are there now:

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
<!-- Wrong: 0.4.0 doesn't have this fix, which a later commit made. -->
- `invoice send` retries when the mail server is busy.
```
<!-- SPDX-SnippetEnd -->

Cutter compares each dated section with what its release listed, and looks at the commits since the newest published release to tell what an added entry is:

- **A commit that added the entry and changed more than documentation** states a new change. The next release lists the entry, and its version is the one the entry calls for. The run's summary says which entry it counts and where it is.
- **Only commits that change [documentation alone](#an-entry-reworded-after-its-release) added it.** It may be a change that waits for a release, or a note that you added to the section on purpose, and Cutter can't tell which. It releases nothing for the entry, writes a warning, and [files an issue](../reference/release.md#issues-for-a-person) that quotes it. If no release has the change, move the entry to `## [Unreleased]`.

Rewording an entry of a dated section, as to fix a typo, releases nothing.

Cutter never edits a dated section, so an entry that the next release lists is also still in the older section. To keep it in one place, move it to `## [Unreleased]` before that release, or delete it from the older section after Cutter has recorded that release. Deleting it earlier takes it out of the release too.

Limits to know:

- With more than 100 commits since the newest published release, Cutter reads none of them, so it warns of every entry that differs from what a release listed, a reworded one too, and releases nothing for it.
- Cutter compares only the sections of versions that your project has a tag of, and leaves a section alone when its release listed none of the section's entries, as when you write a missing section long after the release.
- Cutter carries a fix to your release lines only when its commit adds the entry under `## [Unreleased]`. Cherry-pick a fix whose entry went under a dated section with `git cherry-pick -x`, as [Carrying fixes to release lines](../reference/release.md#carrying-fixes-to-release-lines) describes.

### Before 1.0.0

Semantic Versioning says that a `0.y.z` version "is for initial development. Anything MAY change at any time." Cutter still tells breaking releases apart from the rest before 1.0.0: a breaking release raises the middle number, and any other release raises the last. Someone who depends on `~> 0.4.0`, or `>=0.4.0, <0.5.0`, gets your fixes and none of your breaks.

Once trunk has moved to 0.5, that person stays on 0.4 until they have dealt with the break. A security fix still reaches them: Cutter carries it onto the branch `release/0.4`, and releases it as the next 0.4 version. Your [backport policy](../reference/release.md#the-backport-policy) can have other fixes, or older versions, take part too: [Release branches](releases.md#release-branches).

### 1.0.0

From 1.0.0 on, a breaking change raises the major version. The same entry therefore gets a different version after `0.9.2` than after `1.0.0`:

| What `## [Unreleased]` lists | After `0.9.2` | After `1.0.0` |
| - | - | - |
| An entry marked `**Breaking:**` | `0.10.0` | `2.0.0` |
| An entry under `### Added`, and nothing breaking | `0.9.3` | `1.1.0` |
| Entries under `### Fixed` alone | `0.9.3` | `1.0.1` |

Each kind of change raises the number one place further left after 1.0.0 than before it, except a fix, which raises the last number in both. So from 1.0.0 on, your users can tell an addition from a fix by the version, and can allow both and keep breaking changes out with `~> 1.0`, or `>=1.0.0, <2.0.0`.

No entry calls for 1.0.0: after `0.9.2`, even a breaking one calls for `0.10.0`. So Cutter never picks 1.0.0. A person does.

To release it, you push the tag `v1.0.0` on a commit whose changelog lists something new since the last release. A run for trunk leaves a commit that the tag is on to the run for the tag. Until GitHub publishes that release, [no later commit is released](../reference/release.md#a-v100-tag-with-no-release). With a tag ruleset that targets exactly `v1.0.0`, GitHub lets only your repository's admins push it: [Release 1.0.0](../how-to/release-1.0.md). After 1.0.0, Cutter picks each version by the rules above, and each passing run releases it, as before 1.0.0.

### Pre-releases toward a major version

From 1.0.0 on, you may want people to try 2.0.0 before you release it. With `breaking: pre-release` in [the settings file](../reference/release.md#breaking), a passing run for trunk whose changelog calls for a new major version releases the next pre-release of it instead: `v2.0.0-beta.1`, then `v2.0.0-beta.2` for the next passing run with new entries. Cutter numbers each pre-release from your tags, so a tag whose run stopped uses its number up, as a stopped tag uses its version up, and so does a tag of a pre-release that you push, which Cutter doesn't release: the run for trunk at its commit releases the next number. Cutter orders the numbers as numbers, so `v2.0.0-beta.10` comes after `v2.0.0-beta.9`.

A pre-release is not a release of the major version:

- Cutter creates its release as a prerelease, so GitHub never makes it your repository's latest release.
- Cutter writes no record commit for it. Its entries stay under `## [Unreleased]`, and the notes of each pre-release, and of 2.0.0, list every entry since your last release without a prerelease part.
- It moves no `stable`, starts no release line, and is never the release before a version: 2.0.0 follows the release before the pre-releases, such as 1.4.0.
- Whether a run has anything to release counts what is new since the last pre-release, so a run with no new entry releases nothing.

Cutter never releases the major version itself. You release it as you release 1.0.0: push the tag `v2.0.0` on a commit whose version files state 2.0.0, as [Release the major version after pre-releases](../how-to/release-major-version.md) shows. Until then, fixes that release from trunk in a pre-release still reach the release lines your backport policy keeps living: the first pre-release makes your newest minor version before it, such as 1.4, a release line, so fixes reach `release/1.4`.

Before 1.0.0, the setting changes nothing: a breaking entry raises the minor number.

### Nothing new to release

When `## [Unreleased]` lists nothing that the last release didn't, and no [entry under a dated section](#an-entry-added-under-a-dated-section) is new, there is nothing to release. A passing CI run on trunk says so in its summary and releases nothing, and a run for a tag stops without publishing. A record commit lists nothing new, so its run releases nothing.

## A tag that disagrees with the changelog

Cutter takes the version from the changelog at the commit, and a run for trunk tags the commit with that version. When you push a tag yourself whose version differs from the one the changelog calls for, the run stops before it publishes anything, and its message says which version the changelog calls for. Push a tag of that version on the same commit, or change the changelog in a new commit and release that one.

Cutter checks, and doesn't just follow the tag, because by hand you can pick a version that says nothing broke when something did.

## The release notes

A release's notes are the entries at the released commit that are new since the published release before it, as [The release before it](#the-release-before-it) counts them, each under its `###` heading in the order the changelog has them. Entries written after the released commit stay under `## [Unreleased]` for the next release.

After it publishes a release without a prerelease part, Cutter dates the release in the changelog on the branch the released commit is on: it adds a `## [X.Y.Z] - YYYY-MM-DD` heading, moves the released entries under it, and leaves the newer entries under `## [Unreleased]`. For a release from a `release/X.Y` branch, Cutter also adds the dated section to trunk's changelog, so that trunk records the branch's releases too, and leaves trunk's `## [Unreleased]` as it is: the next release from trunk lists the fix for people on other versions. [The record commit](../reference/release.md#the-record-commit) has the details. You don't make a release commit before a release, and you don't edit a dated section afterward.

## What Cutter doesn't do

- Cutter doesn't read commit messages. Cutter raises no version for a [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) footer such as `BREAKING CHANGE:`, only for changelog entries.
- Cutter doesn't decide whether a change breaks anything. It counts the entries you marked. Whether a change breaks your users is yours to judge.
- Cutter makes no prerelease versions, such as `1.0.0-rc.1`, but the pre-releases of [`breaking: pre-release`](#pre-releases-toward-a-major-version), such as `2.0.0-beta.1`, and reads no tag of any other, such as `v1.0.0-rc.1`: such a tag is never the release before a commit. Only a version with no prerelease part is 1.0.0, comes from a `release/X.Y` branch, or moves `stable`.
