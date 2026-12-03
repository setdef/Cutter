# Release a version

In this guide, you release the next version of a project whose CI workflow already has a `release` job that calls Cutter's release workflow. To set that up, start with [Getting started](../getting-started.md).

## Pick the commit

1. Open your repository's **Actions** tab, and choose your CI workflow.
2. Find the newest run on `trunk` that passed. Its summary shows the version its commit would release as:

   ```text
   4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 3 new entries under Unreleased, one of them under Added, one under Changed, and one under Fixed.
   ```

   Any passing run on trunk will do; the newest gives your users the most.

If the summary says the changelog lists nothing new, there is nothing to release: add the entries your users should read under `## [Unreleased]`, push them, and wait for that commit's run.

If the summary says the commit can't release as a version, as in `4f2a9c1 can't release as v1.0.1: the tag v1.0.1 exists already.`, a tag of that version can't be pushed on it. Its reason is in the summary, and [The summary of a run on a branch](../reference/release.md#the-summary-of-a-run-on-a-branch) lists them. Pick another commit, or change the changelog so that it calls for another version.

Choosing a run that failed doesn't work: CI runs again for the tag, and a failed job there stops the release.

## Tag it and push the tag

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

Push one tag at a time. GitHub starts no workflow for tags when more than three are pushed at once.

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

## Watch it release

The tag push starts a CI run for the tag. When every other job passes, the `release` job:

1. checks the tag, the commit, and the version;
2. publishes the GitHub release `v0.4.0`, with the files that run built and a `SHA256SUMS` file;
3. pushes a commit to trunk, `chore: record v0.4.0 in the changelog`, that dates the release in your changelog.

That last push is a direct push by `github-actions[bot]`. If trunk has a branch rule or a ruleset that stops direct pushes, GitHub refuses it, and the release is published without its record commit, until you let `github-actions[bot]` through: [Let Cutter push to trunk](../reference/README.md#let-cutter-push-to-trunk).

The release's page lists the files and the notes from your changelog. If the run stops instead, its `release` job gives the reason: [Why a run stops](../reference/release.md#why-a-run-stops).

When the release is published and Cutter can't push the record commit, as when another push wins the race three times, the `release` job succeeds and writes a warning that says why. You don't have to run it again: the next run of your CI workflow on trunk pushes the record commit, as [Finishing a release on a later run](../reference/release.md#finishing-a-release-on-a-later-run) describes. A warning that repeats on each run for trunk, such as for a `record-command` that fails, has a cause that only you can put right.

## When the version is wrong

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

## Related

- 1.0.0 is a person's choice, and every release after it is made as this one is: [Release 1.0.0](release-1.0.md).
- Fixing a version people already depend on, after 1.0.0: [Release a fix for an older version](patch-release.md).
- How the version is worked out: [How Cutter picks a version](../explanation/versions.md).
