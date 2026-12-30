# How to stop a release

This guide shows you how to keep a change from being released while its tests are still running. You revert two commits: Cutter's, and the one with the change.

## See whether it's out

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git pull --tags
git log --oneline -5
```
<!-- SPDX-SnippetEnd -->

```text
9c8b7a6 (HEAD -> main, origin/main) chore: release v0.4.0
4f2a9c1 Round totals to cents
```

If Cutter's commit has a tag beside it, such as `tag: v0.4.0`, the release is out: go to [If it's out already](#if-its-out-already). Only 1.0.0 has its tag from the start: [If it's 1.0.0](#if-its-100).

## Revert both commits

Give Cutter's commit first, and then yours:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git revert --no-edit 9c8b7a6 4f2a9c1
git push
```
<!-- SPDX-SnippetEnd -->

The order matters. Cutter's commit moved your changelog entry under a heading with the version number, so your commit reverts cleanly only once Cutter's is out of the way.

Right before Cutter makes the tag, it looks at trunk once more. When it finds its commit reverted, it releases nothing, and the run's summary says so. The version number stays free for your next release.

### If you revert only your change

Cutter releases nothing either: the release has a commit that is reverted, and the run's summary says which. The build cop then takes Cutter's commit back for you, and the other changes come out in the next release. `git revert` can stop at a conflict in the changelog, though, because Cutter's commit is still there.

### If you cancel the run

That stops the release too, but your change stays on trunk. The build cop takes Cutter's commit back, and a later run releases the change: the build cop's own, if somebody pushed meanwhile, or else that of the next push. So revert the change if it isn't fit to go out.

### If it's 1.0.0

You tagged 1.0.0 yourself, so reverting its commit doesn't stop it. Open the run for the tag `v1.0.0` in the **Actions** tab, and cancel it. If your **Releases** page doesn't have 1.0.0, take the tag and the commit back: [If 1.0.0 doesn't come out](release-1.0.md#if-100-doesnt-come-out).

## What happens to the other changes

If other changes were in the same release, they are back under `## [Unreleased]`, and the run of your revert starts their release.

## If it's out already

A published release stays out, since people may have it. Release a better one:

- **It broke code that depends on your project:** [Fix a release that broke compatibility](fix-a-breaking-release.md).
- **It has another fault:** revert or fix the change on trunk, with an entry under `### Fixed`. That releases the next version.

## If you don't want a change to go out yet

Land it behind a feature toggle, a switch in your code that is off until the change is ready. While the toggle is off, nobody can notice the change, so add its changelog entry in the commit that turns the toggle on. Code on trunk goes out with whichever release comes next, so it has to be fit to ship with the toggle off.

A change that people can notice has its entry in the commit that makes it. People who depend on your trunk read in the changelog what has changed since your last release.
