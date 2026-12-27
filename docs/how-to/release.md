# Release a version

In this guide, you release the next version of a project whose CI workflow calls Cutter's cut workflow in a job its build needs, and Cutter's release workflow in its `release` job. To set that up, start with [Getting started](../getting-started.md).

## Land what the release brings

Once your CI passes on trunk, Cutter releases what your changelog lists as new, so releasing is landing the entries your users should read:

1. In the commit that makes a change your users would notice, add an entry under `## [Unreleased]` in your changelog, under `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`, or `### Security`. Start it with `**Breaking:**` when it breaks what a user relies on: [How Cutter picks a version](../explanation/versions.md).
2. Push the commit to trunk.

Nobody pushes a tag. The run for that push tests the commit. Once the tests pass, Cutter makes a commit on yours that writes the next version into your [version files](../reference/release.md#version-files), such as a gem's `lib/invoice/version.rb`, and your build builds that one. In a project that publishes no files, the `release` job makes that commit. No branch has it. When every job passes, the `release` job:

1. tags the commit `v0.4.0`, the version the changelog calls for;
2. publishes the GitHub release `v0.4.0`, with the files that run built and a `SHA256SUMS` file;
3. pushes a commit to trunk, `chore: record v0.4.0 in the changelog`, that dates the release in your changelog and writes `0.4.0` into the version files there.

The run's summary says so, where `4f2a9c1` is your commit, and `9c8b7a6` the one that was released:

```text
4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 3 new entries under Unreleased, one of them under Added, one under Changed, and one under Fixed.
Published the release v0.4.0 of 9c8b7a6e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
```

Commits that land meanwhile don't wait for the release, and aren't in it. When trunk has gone on, the tag is on a commit beside trunk, so `git describe` on trunk gives an earlier release. `git pull` doesn't fetch such a tag: run `git fetch --tags`.

> [!NOTE]
> **A project that calls the version workflow in place of the cut workflow** releases in two runs, unless it publishes no files and sets [`tag-tested-commits-only`](../reference/release.md#tag-tested-commits-only) to `false`. So does one that sets that key to `true`. When a version file states a lower version than the one to release, the run for your push releases nothing, writes the version into the files in a commit on trunk, `chore: write v0.4.0 into the version files`, and starts your CI workflow there. The run of that commit releases it: [The version commit](../reference/release.md#the-version-commit).

The release's page lists the files and the notes from your changelog. Several commits pushed together are tested in one run, and released as one version, from the newest of them.

The run of the record commit releases nothing, since its changelog lists nothing new.

## When a run releases nothing

A run for trunk that passes releases nothing in these cases, and says why in its summary, and the job still succeeds:

- **The changelog lists nothing new.** The summary says `Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2.` Land an entry with your next change.
- **No tag of the version could be released from the commit.** The summary says why, as in `4f2a9c1 can't release as v1.0.1: the tag v1.0.1 exists already.`: [The summary of a run on a branch](../reference/release.md#the-summary-of-a-run-on-a-branch).
- **You stopped it,** with a revert or a setting on trunk: [Stop a release](stop-a-release.md).
- **Something holds the release back,** such as a missing cut job, a release of a newer commit that a run ending first made, or a change to a workflow file on trunk that landed before the run ended, with no GitHub App to tag past it. The run writes a notice or a warning that says what: [Releasing a commit with no tag pushed](../reference/release.md#releasing-a-commit-with-no-tag-pushed) lists each.

A run that holds its release back leaves the entries under `## [Unreleased]`, so the next run that passes releases them with whatever lands meanwhile.

When the release is published and Cutter can't push the record commit, as when another push wins the race three times, the `release` job succeeds and writes a warning that says why. You don't have to run it again: the next run of your CI workflow on trunk pushes the record commit, as [Finishing a release on a later run](../reference/release.md#finishing-a-release-on-a-later-run) describes. A warning that repeats on each run for trunk has a cause that only you can put right.

## Release by pushing a tag

You push a tag yourself for 1.0.0, which Cutter never picks ([Release 1.0.0](release-1.0.md)), and for every release when `.config/cutter.yml` sets [`release-without-tag`](../reference/release.md#release-without-tag) to `false`. The run for the tag releases its commit as described here.

### Pick the commit

1. Open your repository's **Actions** tab, and choose your CI workflow.
2. Find the newest run on trunk that passed. Its summary shows the version its commit would release as:

   ```text
   4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 3 new entries under Unreleased, one of them under Added, one under Changed, and one under Fixed.
   ```

   Any passing run on trunk will do; the newest gives your users the most. With [version files](../reference/release.md#version-files), pick a run whose commit's files state the version, such as the run of a version commit: Cutter doesn't release a tag whose tree states another version.

If the summary says the changelog lists nothing new, there is nothing to release: add the entries your users should read under `## [Unreleased]`, push them, and wait for that commit's run.

If the summary says the commit can't release as a version, as in `4f2a9c1 can't release as v1.0.1: the tag v1.0.1 exists already.`, a tag of that version can't be pushed on it. Its reason is in the summary, and [The summary of a run on a branch](../reference/release.md#the-summary-of-a-run-on-a-branch) lists them. Pick another commit, or change the changelog so that it calls for another version.

Choosing a run that failed doesn't work: CI runs again for the tag, and a failed job there stops the release. With releases from trunk on, a run that passed has most likely released its commit already; tag a commit that has a new entry its run hasn't released, or push the commit and its tag together, as [Release 1.0.0](release-1.0.md#release-100) does.

### Tag it and push the tag

From your clone, with the commit and version the summary shows:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch origin
git tag -a v0.4.0 -m "v0.4.0" 4f2a9c1
git push origin v0.4.0
```
<!-- SPDX-SnippetEnd -->

Push one tag at a time. GitHub doesn't start workflows for tags when more than three are pushed at once.

Use `git tag -a`. A tag made without `-a`, `-s`, or `-m` is a lightweight tag, and Cutter stops the release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
# Wrong: a lightweight tag, which Cutter doesn't release.
git tag v0.4.0 4f2a9c1
```
<!-- SPDX-SnippetEnd -->

### Watch it release

The tag push starts a CI run for the tag, whose cut job gives the tagged commit and the tag's version, so the build carries it. When every other job passes, the `release` job:

1. checks the tag, the commit, and the version;
2. publishes the GitHub release `v0.4.0`, with the files that run built and a `SHA256SUMS` file;
3. pushes a commit to trunk, `chore: record v0.4.0 in the changelog`, that dates the release in your changelog.

That last push is a direct push by `github-actions[bot]`. If trunk has a branch rule or a ruleset that stops direct pushes, GitHub refuses it, and the release is published without its record commit, until you let `github-actions[bot]` through: [Let Cutter push to trunk](../reference/README.md#let-cutter-push-to-trunk).

The release's page lists the files and the notes from your changelog. If the run stops instead, its `release` job reports the reason: [Why a run stops](../reference/release.md#why-a-run-stops).

When the release is published and Cutter can't push the record commit, as when another push wins the race three times, the `release` job succeeds and writes a warning that says why. You don't have to run it again: the next run of your CI workflow on trunk pushes the record commit, as [Finishing a release on a later run](../reference/release.md#finishing-a-release-on-a-later-run) describes. A warning that repeats on each run for trunk has a cause that only you can put right.

### When the version is wrong

When the tag's version isn't the one your changelog calls for, the run stops before it publishes anything and gives the version the changelog calls for. The tag stays: Cutter never moves or deletes one. Push a tag of the right version on the same commit:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git tag -a v0.4.0 -m "v0.4.0" 4f2a9c1
git push origin v0.4.0
```
<!-- SPDX-SnippetEnd -->

The wrong tag points at a commit nobody released. Delete it if your rules allow, or leave it: Cutter releases nothing from it.

On a release branch, the right version may be one the branch can't release, as when you tagged `v1.0.1` on `release/1.0` and the changelog lists a breaking change: [A refused tag on a release branch](patch-release.md#a-refused-tag-on-a-release-branch).

## Related

- Keeping a commit on trunk from its release: [Stop a release](stop-a-release.md).
- 1.0.0 is a person's choice, and every release after it is made as this one is: [Release 1.0.0](release-1.0.md).
- Fixing a version people already depend on, once trunk has moved past it: [Release a fix for an older version](patch-release.md).
- How the version is worked out: [How Cutter picks a version](../explanation/versions.md).
