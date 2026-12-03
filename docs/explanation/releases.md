# Why a release is a tag on a proven commit

Many release tools start a release with a commit: one that raises the version number, dates the changelog, and lands on the main branch before the tag. Cutter releases without one. You pick a commit that is already on trunk and has passed CI, and you tag it, and CI runs again for the tag and releases what it builds there. This page explains why, and what follows from it.

The steps are in [Release a version](../how-to/release.md), and the version rules in [How Cutter picks a version](versions.md).

## Trunk-based development, briefly

In [trunk-based development](https://trunkbaseddevelopment.com/), everyone commits straight to one branch, and CI tests each commit after it lands. Trunk is meant to be releasable at every commit, and a commit that turns it red is reverted at once. On a busy trunk, many people, or many agents, push all day, and nobody stops for a release.

## Why there is no release commit

A release commit has to land on trunk, and then CI has to pass it before anyone can trust it. While its CI runs, other commits land on top of it, and the commit you would release is no longer the newest one. On a busy trunk, waiting for the release commit to be the newest one and green can take a long time, or forever. People then ask everyone else to stop pushing, which is a code freeze in all but name.

Cutter avoids the chase. You tag a commit CI has already passed, wherever trunk has moved since, and nobody makes a commit before the tag. The version comes from the tag: your CI writes it into what it builds for the tag, and nothing is written to trunk before the release. (A project that people install from its git tag, with no build between, has its version file checked instead: [Check the version file of a project installed from its tag](../how-to/check-version-file.md).) Afterward, Cutter records the release on the branch the tag is on, as that branch stands then: one commit that dates the release in your changelog and runs the command you give it to raise your version files. For a tag on a `release/X.Y` branch, a second commit adds the dated section to trunk's changelog, without the command: [The record commit](../reference/release.md#the-record-commit). A record commit can lose a race with another push without harm: Cutter fetches the branch again and tries again.

## Only a proven commit gets a version

A version is a promise to everyone who installs it: this is a release of the project, and it works. Cutter gives a version only to a commit whose CI run passed every job. A skipped job counts as not passed, since nothing ran there. When your CI tests several commits in one run, only the newest of them counts as proven, because only its whole tree was tested.

## The release is what CI tested

A release job that builds your project apart from the tests, on another runner, publishes something nobody tested: a dependency may have moved, or a tool on the runner may differ. Cutter runs as the last job of your CI run for the tag, once every other job in that run has passed, and publishes the files that run uploaded, and no others, with a `SHA256SUMS` file for them. The files carry the tag's version, because your CI wrote it into them before it built and tested them.

## A tag never moves

Once a tag exists, someone may have fetched it, built from it, or pinned it. Cutter never moves or deletes a tag. A run for a tag that points at a commit Cutter can't release stops, and the tag stays where it is; you release a new version from another commit.

## No stored credential

Anyone who obtains a stored token that can push to your repository, or change its workflow files, has the same power over your trunk as you. Cutter's release workflow uses only the token GitHub gives each run, with the permissions your workflow grants it, and that token expires when the run ends. Not in v0.1.5 or earlier: [setdef/Cutter#14](https://github.com/setdef/Cutter/issues/14). The release workflow can also take a GitHub App, to move the branch `stable` to a release whose workflow files differ from your default branch's, which that token can't do: [Tokens and permissions](security.md#a-github-app).

GitHub limits what that token can do. It refuses a release made with it when the release's target commit changes a workflow file compared with your default branch. A release tool that creates the tag together with the release, by naming the commit to target, fails for any commit behind a trunk that has changed its workflows since. Cutter creates each release from a tag that already exists, which you pushed.

## Release branches, once people depend on 1.0

Before 1.0.0, a fix ships as the next release from trunk: nobody expects a fix to an older `0.x` line.

A library can't do that after 1.0.0. People who depend on 1.0 can't take 1.1's changes just to get a fix, so the fix has to ship as `1.0.1`, even after trunk has moved on to 1.1 and beyond. This is the practice [branch for release](https://trunkbaseddevelopment.com/branch-for-release/) describes, in its late form:

- You release from tags on trunk, and cut a `release/1.0` branch from the `v1.0.0` tag only when 1.0 needs a fix.
- You fix the bug on trunk first, with a test, and then cherry-pick the fix onto the release branch. Fixing the release branch first risks the fix never reaching trunk, and the bug coming back in the next release.
- CI runs on the release branch too, and Cutter releases `v1.0.1` from it the same way it releases from trunk.

An application you deploy continuously doesn't need release branches: it ships the fix from trunk. A library does, because its users choose when to upgrade.

## What this costs

- Someone pushes each tag. Cutter doesn't decide when to release; each passing CI run on trunk shows in its summary the version its commit would release as.
- Each released commit runs CI twice: once on trunk, and once for its tag.
- After 1.0.0, each active release branch runs CI too, so you pay for its runs alongside trunk's.
