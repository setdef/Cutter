# Why a release is a tag on a proven commit

Many release tools start a release with a commit: one that raises the version number, dates the changelog, and lands on the main branch before the tag. Cutter releases without one. When CI passes a commit on trunk whose changelog lists something new, the last job of that run tags the commit and releases what that run built and tested. Nobody pushes a tag but for 1.0.0, and no second run tests the commit. This page explains why, and what follows from it.

The steps are in [Release a version](../how-to/release.md), and the version rules in [How Cutter picks a version](versions.md).

## Trunk-based development, briefly

In [trunk-based development](https://trunkbaseddevelopment.com/), everyone commits straight to one branch, and CI tests each commit after it lands. Trunk is meant to be releasable at every commit, and a commit that turns it red is reverted at once. On a busy trunk, many people, or many agents, push all day, and nobody stops for a release.

## Why there is no release commit

A release commit has to land on trunk, and then CI has to pass it before anyone can trust it. While its CI runs, other commits land on top of it, and the commit you would release is no longer the newest one. On a busy trunk, waiting for the release commit to be the newest one and green can take a long time, or forever. People then ask everyone else to stop pushing, which is a code freeze in all but name.

Cutter avoids the chase. The run that passes a commit releases that commit, wherever trunk has moved since. The version comes from your changelog and your tags: a job early in the run asks Cutter for it, and your CI writes it into what it builds. A project that people install from its git tag, with no build between, needs the version in its files before the tag, and a tag can point only at a commit that exists. When you list such files, or Cutter finds them, which it does for the common kinds when you list none, a passing run whose files don't state its version writes the version into them in a commit of its own and releases nothing, and the run of that commit, the first and only CI run of the commit it releases, releases it: [Keep the version files of a project installed from its tag in step](../how-to/check-version-file.md). Unlike a release commit, it needn't be the newest commit when its run passes: the run of any later commit, whose files state the version too, releases it. Afterward, Cutter records the release on the branch the released commit is on, as that branch stands then: one commit that dates the release in your changelog and runs the command you give it to raise your version files. For a release from a `release/X.Y` branch, a second commit adds the dated section to trunk's changelog, without the command: [The record commit](../reference/release.md#the-record-commit). A record commit can lose a race with another push without harm: Cutter fetches the branch again and tries again.

## Only a proven commit gets a version

A version is a promise to everyone who installs it: this is a release of the project, and it works. Cutter gives a version only to a commit whose CI run passed every job. A skipped job counts as not passed, since nothing ran there. When your CI tests several commits in one run, only the newest of them counts as proven, because only its whole tree was tested, so that one is released.

Runs end out of order: a run for an older commit can end after a newer commit's run has released. Cutter then releases nothing from the older commit, since a release after a newer one would carry a version and notes from before it. The newer release holds its changes already.

## The release is what CI tested

A release job that builds your project apart from the tests, on another runner, publishes something nobody tested: a dependency may have moved, or a tool on the runner may differ. Cutter runs in the `release` job of the CI run that tested the commit, once every job of the run has ended and passed, and publishes the files that run uploaded, and no others, with a `SHA256SUMS` file for them. The files carry the release's version, because your CI wrote it into them before it built and tested them, as the version job named it. Cutter checks that the version job named that version, with the same commit of Cutter and the same inputs, and releases nothing when it didn't.

## A tag never moves

Once a tag exists, someone may have fetched it, built from it, or pinned it. Cutter makes a tag only for a release it is about to publish, and never moves or deletes one. A run for a tag that points at a commit Cutter can't release stops, and the tag stays where it is; you release a new version from another commit.

## No stored credential

Anyone who obtains a stored token that can push to your repository, or change its workflow files, has the same power over your trunk as you. Cutter's release workflow uses only the token GitHub gives each run, with the permissions your workflow grants it, and that token expires when the run ends. The release workflow can also take a GitHub App, to move the branch `stable` to a release whose workflow files differ from your default branch's, which that token can't do. It also takes the App to tag a commit that it releases with no tag pushed, where the commit's workflow files differ from your default branch's: [Tokens and permissions](security.md#a-github-app).

GitHub limits what that token can do. It refuses a release made with it when the release's target commit changes a workflow file compared with your default branch. A release tool that creates the tag together with the release, by naming the commit to target, fails for any commit behind a trunk that has changed its workflows since. Cutter creates the tag first, in a request of its own, and then the release of the tag that exists, with no target commit.

## Release branches, once people depend on 1.0

Before 1.0.0, a fix ships as the next release from trunk: nobody expects a fix to an older `0.x` line.

A library can't do that after 1.0.0. People who depend on 1.0 can't take 1.1's changes just to get a fix, so the fix has to ship as `1.0.1`, even after trunk has moved on to 1.1 and beyond. This is the practice [branch for release](https://trunkbaseddevelopment.com/branch-for-release/) describes, in its late form:

- You release from trunk, and a backport policy says which older versions take fixes, and how long: by default the newest line, and for security fixes the newest line of each of the two newest major versions, until you write a policy of your own.
- You fix the bug on trunk first, with a test, and Cutter cherry-picks the fix onto each release branch the policy keeps living once trunk releases it, cutting a version's `release/1.0` branch from its newest tag when it first takes a fix. Fixing the release branch first risks the fix never reaching trunk, and the bug coming back in the next release.
- CI runs on the release branch too, and Cutter releases `v1.0.1` from it the same way it releases from trunk. A fix whose CI fails on the branch didn't work there, and the build cop reverts it, as it reverts any commit that turns a branch red.

An application you deploy continuously doesn't need release branches: it ships the fix from trunk. A library does, because its users choose when to upgrade.

## What this costs

- After 1.0.0, each active release branch runs CI too, so you pay for its runs alongside trunk's.

Releasing from trunk adds three more costs:

- Each commit that lands with a new entry and passes CI is released. To hold changes back, land them without entries, or behind a flag that is off, until they are ready; or set `release-without-tag` to `false`, and push tags yourself.
- Each build job reads the version from a job of Cutter's that runs early in each CI run, which costs that job's runner time, and both jobs pin the same commit of Cutter.
- A run for trunk waits for any release in progress before its `release` job runs, since one release runs at a time.
