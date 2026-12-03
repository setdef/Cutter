# Release a fix for an older version

In this guide, you release a fix for a version that people already depend on, after trunk has moved past it: for example, `v1.0.4` while trunk is at 1.2. You fix the bug on trunk, and Cutter carries the fix onto the `release/1.0` branch, where the branch's passing run releases it.

Not in v0.2.0 or earlier: [setdef/Cutter#59](https://github.com/setdef/Cutter/issues/59). With v0.2.0, cut the branch yourself from the newest tag of its minor version, with `git switch -c release/1.0 v1.0.3` and `git push origin release/1.0`, and bring each fix over as [When Cutter skips a fix](#when-cutter-skips-a-fix) shows; the branch's passing run releases it.

This applies from 1.0.0 on. Before 1.0.0, release the fix from trunk as the next version: [Release a version](release.md). The guide describes a repository's one project. A package of several gets its fixes on a release branch named with its tag prefix: [Release a fix for an older version of a package](release-packages.md#release-a-fix-for-an-older-version-of-a-package).

## Before you start

- Your CI workflow runs on pushes to `release/**`, as [Getting started](../getting-started.md) shows.
- The [build cop](build-cop.md) runs with `revert: true`, and its `branches` input holds `release/*`, as it does by default. It reverts a fix whose CI run fails on a release branch, which is how Cutter skips a fix that doesn't work there.
- Where your release branches' workflow files differ from trunk's, as they do once trunk changes a workflow file, the release workflow has a [GitHub App](../reference/release.md#a-github-app). Without one, Cutter pushes nothing to such a branch, files an issue titled `` `release/1.0` needs a GitHub App, and fixes wait for it ``, and the branch's runs release nothing.

## Fix the bug on trunk first

Reproduce the bug on trunk, and fix it there in one commit, with a test that fails without the fix and an entry under `### Fixed` in `## [Unreleased]`. Keep anything else out of that commit: a commit that also adds an entry under `### Added`, `### Changed`, `### Deprecated`, or `### Removed`, or marks its entry `**Breaking:**`, isn't carried, since a release branch releases patches alone.

Fixing the release branch first, and bringing the fix to trunk afterward, risks the fix never reaching trunk, and the bug coming back in the next release. Only when the bug can't be reproduced on trunk at all does the fix start on the release branch, as [A fix for one branch alone](#a-fix-for-one-branch-alone) shows, and then it goes to trunk in the same piece of work.

Push the fix. The trunk run that passes releases it, as the next version from trunk.

## Let Cutter carry the fix

The run that published the fix from trunk carries it onto each release branch whose CI run on its tip passed. Its summary says so:

```text
Carried 7c1e5ab onto release/1.0 in 3d9e0f2, and started ci.yml there.
```

The branch's CI run for that commit releases `v1.0.4` once it passes, as a run for trunk does:

```text
3d9e0f2 would release as v1.0.4: CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
Published the release v1.0.4 of 3d9e0f2a4c6e8b0d1f3a5c7e9b1d3f5a7c9e1b3d.
```

The cherry-picked commit's message ends with `(cherry picked from commit 7c1e5ab…)`, which holds the SHA of the fix on trunk, and the branch's changelog gets the fix's entry under its own `## [Unreleased]`. Cutter dates `v1.0.4` in the branch's changelog, and adds its dated section to trunk's changelog too, so trunk's changelog records every release.

Cutter moves `stable` only when the patch is the highest version released so far, which it isn't once 1.1.0 is out.

## Where release branches come from

You don't cut them. When trunk releases a newer minor version, such as `v1.1.0`, Cutter cuts `release/1.0` from the newest 1.0 tag and starts your CI workflow there. That run carries every fix trunk released since that tag, and releases them as a patch of 1.0.

A branch you cut yourself, from a tag, is a release branch the same way, and Cutter never cuts over one that exists. When GitHub refuses the cut, Cutter doesn't try again, and an issue titled `` `release/1.1` was not cut, and fixes for it wait for you `` says to cut the branch yourself.

## When Cutter skips a fix

When the fix's cherry-pick conflicts on the branch in a file other than the changelog, Cutter carries the rest and says which it skipped, and why:

```text
Cutter skipped on release/1.0 7c1e5ab, since its cherry-pick conflicts in lib/invoice/total.rb.
```

Bring the fix over yourself, resolving the conflict for the branch's code, and keep `-x`, so that Cutter finds the fix on the branch:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch origin
git switch release/1.0
git pull --ff-only
git cherry-pick -x 7c1e5ab
# Resolve the conflicts, then:
git add lib/invoice/total.rb CHANGELOG.md
git cherry-pick --continue
git push origin release/1.0
```
<!-- SPDX-SnippetEnd -->

In the changelog, keep the branch's sections, and add only the fix's entry under `## [Unreleased]`. Cherry-pick, and never merge, between trunk and a release branch: a merge brings everything else along. The branch's passing run releases the patch.

When the build cop reverts a fix because the branch's CI fails with it, the fix didn't work on that branch, and Cutter doesn't carry it there again. Bring it over by hand, as above, if the branch needs it.

## A fix for one branch alone

For a bug that trunk doesn't have, commit the fix on the release branch, with its test and an entry under `### Fixed`, and push it. The branch's passing run releases it, and carries anything the branch still lacks.

## When a release branch is red

When a CI run on a branch's tip fails for a cause of the branch's own, Cutter carries nothing there and files an issue titled `` `release/1.0` is red, and fixes wait for it ``. Put the branch right with a commit of your own. Its passing run carries every fix the branch lacks, in order, and closes the issue.

When the tip is a fix Cutter carried that failed, and no build cop reverts it, the issue is titled `` `release/1.0` waits for a revert of a fix ``. Revert that commit with `git revert`, and push.

## When the branch is done

Once nobody depends on 1.0 any more, delete `release/1.0`. Cutter carries nothing more there and never cuts it again. Its releases' tags stay, and you can cut the branch again from the newest one.
