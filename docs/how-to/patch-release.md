# Release a fix for an older version

In this guide, you release a fix for a version that people already depend on, after trunk has moved past it: for example, `v1.0.4` while trunk is at 1.2. You say which versions take fixes, fix the bug on trunk, and Cutter carries the fix onto the `release/1.0` branch and releases it once the branch's CI passes.

The steps are the same below 1.0.0, as for `v0.11.2` while trunk is at 0.12, where a project with no policy of its own gets fewer fixes carried, and an old version may need a change to its workflows first: [Fix a version below 1.0.0](#fix-a-version-below-100). The guide describes a repository's one project. A package of several gets its fixes on a release branch named with its tag prefix: [Release a fix for an older version of a package](release-packages.md#release-a-fix-for-an-older-version-of-a-package).

The examples are of a gem, `invoice`, whose `lib/invoice/version.rb` states its version. Such a file is a [version file](../reference/release.md#version-files), whether you list it in `.config/cutter.yml` or Cutter finds it. While a version file states a lower version than the one to release, a release takes two CI runs, on trunk and on a release branch alike. The first passing run writes the version into the files in a commit, such as `chore: write v1.0.4 into the version files`, and releases nothing. The passing run of that commit releases the version. With no version files, the first passing run releases it.

## Before you start

- Your backport policy keeps the version's line living for the fix's kind. With no `backports` key in `.config/cutter.yml`, or no file, the default policy does, for the newest line below trunk's and, for a security fix, the newest line of each of the two newest major versions. Below 1.0.0, it does so for a security fix alone. A policy you write, as [Say which versions take fixes](#say-which-versions-take-fixes) shows, replaces the default for each kind it covers, and `.config/cutter.yml` holds it.
- Your CI workflow runs on pushes to `release/**`, as [Getting started](../getting-started.md) shows.
- The [build cop](build-cop.md) runs with `revert: true`, and its `branches` input holds `release/*`, as it does by default. It reverts a fix whose CI run fails on a release branch, which is how Cutter skips a fix that doesn't work there.
- Where trunk changed a workflow file since a version's newest tag, and that version has no release branch yet, the release workflow has a [GitHub App](../reference/release.md#a-github-app), or you cut the branch yourself. Otherwise GitHub can refuse the push that cuts it, and Cutter files an issue titled `` `release/1.0` needs a GitHub App, and fixes wait for it ``. [Workflow files that differ](../reference/release.md#workflow-files-that-differ) has the command that cuts it. Once the branch exists, its runs take fixes and release without an App.

## Say which versions take fixes

Add a `backports` key to `.config/cutter.yml`, with rules for `### Fixed` fixes and for `### Security` fixes. This policy carries each fix onto the two newest minor versions below trunk's, and a security fix also onto each minor version whose first release is less than two years old:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed:
    - newest-minors: 2
  security:
    - newest-minors: 2
    - released-within-days: 730
```
<!-- SPDX-SnippetEnd -->

With trunk at 1.2, both kinds go to 1.1 and 1.0. A kind you leave out takes the default, and with an empty list, such as `fixed: []`, Cutter carries no fix of that kind to any branch. The rules, the default, and how to end a version's line on a date, are in [The backport policy](../reference/release.md#the-backport-policy).

## Fix the bug on trunk first

Reproduce the bug on trunk, and fix it there in one commit, with a test that fails without the fix and an entry under `### Fixed` in `## [Unreleased]`. Keep anything else out of that commit: a commit that also adds an entry under `### Added`, `### Changed`, `### Deprecated`, or `### Removed`, or marks its entry `**Breaking:**`, isn't carried, since a release branch releases patches alone.

Fixing the release branch first, and bringing the fix to trunk afterward, risks the fix never reaching trunk, and the bug coming back in the next release. Only when the bug can't be reproduced on trunk at all does the fix start on the release branch, as [A fix for one branch alone](#a-fix-for-one-branch-alone) shows, and then it goes to trunk in the same piece of work.

Push the fix. Once CI passes, Cutter releases it as the next version from trunk, such as `v1.2.1`. With version files, Cutter first writes `1.2.1` into them in a version commit, and releases from that commit's run.

## Let Cutter carry the fix

The run that published the fix from trunk carries it onto each line that your backport policy keeps living for the fix's kind, where the CI run on the branch's tip passed. Its summary says so:

```text
Carried 7c1e5ab onto release/1.0 in 3d9e0f2, and started ci.yml there.
```

The carried commit's version files state the branch's last version, `1.0.3`, so its CI run releases nothing. Once that run passes, Cutter writes `1.0.4` into them on the branch, and the summary says so:

```text
3d9e0f2 would release as v1.0.4: CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
the version files at 3d9e0f2 don't all state 1.0.4: lib/invoice/version.rb states 1.0.3, so Cutter releases nothing from 3d9e0f2: it wrote v1.0.4 into them in 8a4b6c2 on release/1.0, and started ci.yml there
```

The CI run of the version commit, `8a4b6c2`, releases `v1.0.4` once it passes:

```text
8a4b6c2 would release as v1.0.4: CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
Published the release v1.0.4 of 8a4b6c2d1f0e9a8b7c6d5e4f3a2b1c0d9e8f7a6b.
```

With no version files, the carried commit's run publishes `v1.0.4` itself, and there is no version commit.

The cherry-picked commit's message ends with `(cherry picked from commit 7c1e5ab…)`, which holds the SHA of the fix on trunk, and the branch's changelog gets the fix's entry under the branch's `## [Unreleased]`. Cutter dates `v1.0.4` in the branch's changelog, with a section for any release before it that the changelog lacks, as the first patch of 1.0 finds none for `v1.0.0`, and adds its dated section to trunk's changelog too, so trunk's changelog records the branch's releases as well as trunk's.

Cutter moves `stable` only when the patch is the highest version released so far, which it isn't once 1.1.0 is out. The same holds for [GitHub's latest release](../reference/release.md#githubs-latest-release), so links to `releases/latest` keep downloading 1.2. If Cutter publishes your project to npm, the patch gets the tag `release-1.0` there, and `npm install` keeps taking 1.2: [Dist-tags](../reference/npm.md#dist-tags). If it keeps a Homebrew formula in step, the formula stays at 1.2: [What changes in a formula](../reference/homebrew.md#what-changes-in-a-formula). If it proposes your releases to WinGet, the patch gets a request of its own, and `winget install` keeps taking 1.2.

## Where release branches come from

You don't cut them. When a run publishes a fix from trunk, and a line your backport policy keeps living has no branch yet, Cutter cherry-picks the fix onto the line's newest tag and pushes it as the line's branch, then starts your CI workflow there. Cutter then releases the patch, as [Let Cutter carry the fix](#let-cutter-carry-the-fix) shows.

The summary of the run from trunk says:

```text
Cut release/1.0 from v1.0.3 with 7c1e5ab carried onto it in 3d9e0f2, and started ci.yml there.
```

A line that no fix reaches gets no branch. A branch you cut yourself, from a tag, is a release branch the same way, and Cutter carries onto it as it is.

## Fix a version below 1.0.0

Before 1.0.0, a breaking release raises the middle number, so with trunk at 0.12, people stay on 0.11 until they have dealt with the break. With no `backports` setting, a security fix that releases from trunk goes onto `release/0.11`, the newest version below trunk's, and other fixes go nowhere. To carry those too, onto the two newest versions below trunk's, write the policy:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed:
    - newest-minors: 2
  security:
    - newest-minors: 2
```
<!-- SPDX-SnippetEnd -->

Cutter carries each fix that the branch lacks since its version's newest tag, so also one that trunk released before you wrote the policy, or before you used Cutter. The next release from trunk carries it.

### Change the pins of an old version

The branch's CI runs the workflows on the branch, which are those of the version's newest tag. Cutter v2.8.0 and earlier release nothing from a branch such as `release/0.11`. Look at which release of Cutter the tag's workflows pin:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch --tags origin
git grep -n 'setdef/Cutter/' v0.11.1 -- .github/workflows
```
<!-- SPDX-SnippetEnd -->

If it is one of those, cut the branch yourself, or take the one that Cutter has cut, and change the pins there. In this example, `7c1e5ab` is the fix on trunk:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git switch -c release/0.11 v0.11.1
# Or, when the branch exists:
# git switch release/0.11 && git pull --ff-only

# Change every pin of Cutter in .github/workflows/ to the release that trunk's
# workflows pin, then:
git commit -am "ci: release from this branch"

# Leave this out when the branch has the fix already.
git cherry-pick -x 7c1e5ab
git push origin release/0.11
```
<!-- SPDX-SnippetEnd -->

Once the branch's CI passes, Cutter releases `v0.11.2`, as [Let Cutter carry the fix](#let-cutter-carry-the-fix) shows. When the cherry-pick conflicts, resolve it as [When Cutter skips a fix](#when-cutter-skips-a-fix) shows. A major version of Cutter between the two pins may ask for other changes to the workflows or to `.config/cutter.yml`: [Pinning Cutter](../reference/README.md#pinning-cutter) says where to read which.

> [!WARNING]
> **Push the pins together with the fix when you deleted the release of `v0.11.1`,** as after a mistake in it. With its release gone, what it listed counts as not released yet. If you push the pins alone, Cutter releases `v0.11.2` with the mistake still in it.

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

In the changelog, keep the branch's sections, and add only the fix's entry under `## [Unreleased]`. Cherry-pick, and never merge, between trunk and a release branch: a merge brings everything else along. The branch's CI then releases the patch, as [Let Cutter carry the fix](#let-cutter-carry-the-fix) shows.

When the build cop reverts a fix because the branch's CI fails with it, the fix didn't work on that branch, and Cutter doesn't carry it there again. Bring it over by hand, as above, if the branch needs it.

## A fix for one branch alone

For a bug that trunk doesn't have, commit the fix on the release branch, with its test and an entry under `### Fixed`, and push it. The branch's CI releases it, as [Let Cutter carry the fix](#let-cutter-carry-the-fix) shows, and Cutter carries anything the branch still lacks.

## A refused tag on a release branch

The run for a tag you push on a release branch stops when the changelog calls for another version, as when you tag `v1.0.1` on a commit of `release/1.0` whose changelog lists a breaking change. The tag uses `1.0.1` up, and the change stays unreleased: it calls for `2.0.0`, so the branch doesn't release a patch. The same holds for a breaking change tagged `v0.11.2` after `v0.11.1`, which calls for `0.12.0`.

Revert the commit that made the change on the release branch, its changelog entry with it, and push:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git switch release/1.0
git pull --ff-only
# 5b0c1d2 is the commit that made the breaking change.
git revert 5b0c1d2
git push origin release/1.0
```
<!-- SPDX-SnippetEnd -->

Once the branch's CI passes, Cutter releases what is left as `v1.0.2`. With nothing left to release, the next fix on the branch releases as `v1.0.2`.

## When a release branch is red

When a CI run on a branch's tip fails for a cause other than a fix Cutter carried, Cutter carries no fix there and files an issue titled `` `release/1.0` is red, and fixes wait for it ``. Push a commit that puts the branch right. Once the branch's CI passes, Cutter carries every fix the branch lacks, in order, and closes the issue.

When the tip is a fix Cutter carried that failed, and no build cop reverts it, the issue is titled `` `release/1.0` waits for a revert of a fix ``. Revert that commit with `git revert`, and push.

## When the branch is done

Once nobody depends on 1.0 any more, end its line in the backport policy: give it an end-of-life date, the last day it takes a fix, or let the rules stop listing it as newer versions release. Cutter carries no more fixes there, and says so in the summary:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  end-of-life:
    release/1.0: "2027-06-30"
```
<!-- SPDX-SnippetEnd -->

Then delete `release/1.0` if you like; its releases' tags stay. Deleting the branch alone ends nothing: while the policy keeps 1.0 living, the next fix it takes cuts the branch again from the newest 1.0 tag.
