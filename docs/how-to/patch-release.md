# Release a fix for an older version

In this guide, you release a fix for a version that people already depend on, after trunk has moved past it: for example, `v1.0.1` while trunk is working toward 1.2. You fix the bug on trunk, cherry-pick the fix onto a `release/1.0` branch, and release from that branch.

This applies from 1.0.0 on. Before 1.0.0, release the fix from trunk as the next version: [Release a version](release.md). It describes a repository's one project. A package of several releases its fix from a release branch named with its tag prefix: [Release a fix for an older version of a package](release-packages.md#release-a-fix-for-an-older-version-of-a-package).

## Fix the bug on trunk first

Reproduce the bug on trunk, fix it there with a test that fails without the fix, and push it, with a changelog entry under `### Fixed`. Wait until trunk's CI run for that commit passes.

Fixing the release branch first, and bringing the fix to trunk afterward, risks the fix never reaching trunk, and the bug coming back in the next release. Only when the bug can't be reproduced on trunk at all does the fix start on the release branch, and then it goes to trunk in the same piece of work.

## Cut the release branch, if it doesn't exist

The branch for 1.0's fixes starts at the newest 1.0 release's tag. Cut it only when 1.0 first needs a fix:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch origin --tags
git switch -c release/1.0 v1.0.0
git push origin release/1.0
```
<!-- SPDX-SnippetEnd -->

Pushing the branch starts a CI run on it, as on trunk, and the build cop guards it.

## Cherry-pick the fix

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git switch release/1.0
git cherry-pick -x 7c1e5ab
git push origin release/1.0
```
<!-- SPDX-SnippetEnd -->

`-x` adds a line naming the trunk commit to the cherry-picked commit's message, so anyone can trace the fix back. Cherry-pick, and never merge, between trunk and a release branch: a merge brings everything else along.

The cherry-pick brings the fix's changelog entry onto the branch, under `## [Unreleased]`. If it conflicts there, keep the release branch's sections, and add only the fix's entry.

## Release it

Not in v0.1.7 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54).

The branch's CI run for the cherry-picked commit releases it once it passes, with no tag pushed, as a run for trunk does. Its summary shows the version and the release:

```text
3d9e0f2 would release as v1.0.1: CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
Published the release v1.0.1 of 3d9e0f2a4c6e8b0d1f3a5c7e9b1d3f5a7c9e1b3d.
```

A release branch's workflow files usually differ from trunk's, once trunk has changed one since the release the branch was cut from, and GitHub refuses the run's token a tag at such a commit. Give the release workflow a [GitHub App](../reference/release.md#a-github-app) to tag it, and without one the run writes a notice and releases nothing; push the tag yourself instead, as an account that may push workflow changes.

To push the tag yourself, tag that commit on the release branch, and push the tag:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git tag -a v1.0.1 -m "v1.0.1" 3d9e0f2
git push origin v1.0.1
```
<!-- SPDX-SnippetEnd -->

Either way, Cutter releases `v1.0.1` from the branch, dates it in the branch's changelog, and adds its dated section to trunk's changelog too, so trunk's changelog records every release. The fix's entry stays under trunk's `## [Unreleased]`, since the next release from trunk brings the fix to everyone on other versions.

Cutter moves `stable` only when `v1.0.1` is the highest version released so far, which it isn't once 1.1.0 is out.

## When the branch is done

Once nobody depends on 1.0 any more, delete `release/1.0`. Its releases' tags stay, and you can cut the branch again from the newest one.
