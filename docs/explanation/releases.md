# Why a release is a tag on a proven commit

Many release tools start a release with a commit: one that raises the version number, dates the changelog, and lands on the main branch before the tag. Cutter releases without one. When CI passes a commit on trunk whose changelog lists something new, that run releases it: Cutter writes the version in a commit on top of the tested one, and doesn't push that commit to a branch. Your build builds that commit, and the last job of the run tags it and publishes what was built. Nobody pushes a tag but for 1.0.0, and there is no second run. This page explains why, and what follows from it.

The steps are in [Release a version](../how-to/release.md), and the version rules in [How Cutter picks a version](versions.md).

## Trunk-based development, briefly

In [trunk-based development](https://trunkbaseddevelopment.com/), everyone commits straight to one branch, the trunk, and CI tests each commit after it lands. In your repository, that branch may be called `main`, `trunk`, or anything else: Cutter takes its name from [your settings](../reference/release.md#trunk-and-stable). Trunk is meant to be releasable at every commit, and a commit that turns it red is reverted at once. On a busy trunk, many people, or many agents, push all day, and nobody stops for a release.

## Why there is no release commit

A release commit has to land on trunk, and then CI has to pass it before anyone can trust it. While its CI runs, other commits land on top of it, and the commit you would release is no longer the newest one. On a busy trunk, waiting for the release commit to be the newest one and green can take a long time, or forever. People then ask everyone else to stop pushing, which is a code freeze in all but name.

Cutter avoids the chase. The run that passes a commit releases it, wherever trunk has moved since.

One thing has to change on the way. A project that people install from its git tag needs its version in its files before the tag, and a tag can point only at a commit that exists. So once your tests pass, Cutter makes a commit on the one they tested, which writes the version into your version files and changes nothing else, and your build builds that one: [The cut workflow](../reference/cut.md). It is a release commit that doesn't have to land. No branch has it when Cutter tags it, so it can't lose a race, nobody waits for it, and nothing that others push gets into it.

Is that still the commit CI tested? All but the lines that state the version is, down to each file's mode, and Cutter compares the two trees before it makes the tag. Whatever a new version changes in your project shows in the build, which takes that commit, and in every test of what you built. You choose which of your checks need the version in the tree, and run those after the cut.

Afterward, Cutter records the release on the branch, as that branch stands then: one commit that dates the release in your changelog and writes the version into the files there. While nobody has pushed since the run's commit, Cutter makes that one on the released commit, so your branch then has both. For a release from a `release/X.Y` branch, a second commit adds the dated section to trunk's changelog: [The record commit](../reference/release.md#the-record-commit). A record commit can lose a race with another push without harm: Cutter fetches the branch again and tries again.

A project that builds and publishes nothing but its tag has no use for that commit before the release, so the last job of the run can make it, right before the tag. Cutter can't tell such a project from one that publishes something else, such as an npm package in a job after the release, so the project [says so](../reference/release.md#tag-tested-commits-only).

A project may want its CI to test every commit that it tags, whole. It says so in [a setting](../reference/release.md#tag-tested-commits-only), and Cutter writes the version in a commit on trunk first. The run of that commit, or of a later one, releases the version: [The version commit](../reference/release.md#the-version-commit). Each version then costs one more CI run and waits for it.

## Only a proven commit gets a version

Cutter gives a version only to a commit whose CI run passed every job. A skipped job counts as not passed, since nothing ran there. When your CI tests several commits in one run, only the newest of them counts as proven, because only its whole tree was tested, so that one is released.

Runs end out of order: a run for an older commit can end after a newer commit's run has released. Cutter then releases nothing from the older commit, since a release after a newer one would carry a version and notes from before it. The newer release holds its changes already.

## The release is what CI tested

A release job that builds your project apart from the tests, on another runner, publishes something nobody tested: a dependency may have moved, or a tool on the runner may differ. Cutter runs in the `release` job of the CI run that tested the commit, once every job of the run has ended and passed, and publishes the files that run uploaded, and no others, with a `SHA256SUMS` file for them. The files carry the release's version, because your CI built them from the commit that states it, or wrote the version job's output into them. Cutter checks that the run cut that version, or that its version job outputs it, with the same commit of Cutter and the same settings, and releases nothing when it didn't.

## A tag never moves

Once a tag exists, someone may have fetched it, built from it, or pinned it. Cutter makes a tag only for a release it is about to publish, and never moves or deletes one. A run for a tag that points at a commit Cutter can't release stops, and the tag stays where it is; you release a new version from another commit.

## No stored credential

Anyone who obtains a stored token that can push to your repository, or change its workflow files, has the same power over your trunk as you. Cutter's release workflow uses only the token GitHub gives each run, with the permissions your workflow grants it, and that token expires when the run ends. The release workflow can also take a GitHub App, for a tag, a branch, or a push that GitHub refuses that token, as it can at a commit with a workflow file that no branch's tip has: [Tokens and permissions](security.md#a-github-app).

GitHub limits what that token can do. GitHub refuses a release made with that token when the release's target commit changes a workflow file compared with your default branch. A release tool that creates the tag together with the release, by naming the commit to target, fails for any commit behind a trunk that has changed its workflows since. Cutter creates the tag first, in a separate request, and then the release of the tag that exists, with no target commit.

## Packages go out after the release

A release on GitHub comes first, and a job after it publishes to each place that you choose: the package registries RubyGems.org, npm, and PyPI, Homebrew and Scoop, which each read a repository of yours, or WinGet, which reads one of Microsoft's. The order matters. GitHub's release can be the record of what went out only if a registry never has a version that GitHub lacks.

A registry can be down, or refuse a package for a setting that says nothing about your commit. So a job that can't publish stays green and files an issue. If it failed, the run of a commit whose tests passed would be red, and the build cop would revert a change that is already released. The issue has the way out, and running the job again publishes only what the registry lacks.

Nobody on your side approves a version on the way. The commit has passed every test you gave it, and an approval per version would bring back the person whom the release did without. npm offers that approval, called staged publishing, and Cutter has npm trust your workflow to publish directly instead. Who may push to your trunk therefore decides what reaches your users: [Who may release](security.md#who-may-release).

Your first contact with a registry is the exception, since a registry has to learn once that the package is yours. RubyGems.org takes a gem from your computer, so `cutter connect rubygems` gives it the one that GitHub has published already. npm trusts a workflow only for a package that it has, and forgets a workflow that publishes nothing for 2 days. If `cutter connect npm` published the real files, CI would have nothing left to publish, and npm would forget it before your next release. So it puts a placeholder there that no package manager installs, and the first version that anybody can use comes from CI, as every later one does.

PyPI takes a workflow for a project that isn't there yet, and the first version creates the project. But it takes one on its website alone, from a person, and has no request that adds a publisher or lists one. A program could sign in with your password and send the website's forms for you. It would then ask you to type your PyPI password into a terminal, and would break whenever the pages change. So `cutter connect pypi` finds each value and shows you where it goes, and you add it.

Homebrew and Scoop have no registry to publish to. Homebrew reads a formula, and Scoop a manifest, from a repository of yours, and each points at the files of your GitHub release. So there is no account to connect, and the question is how a run of one repository may push to another. GitHub gives a run a token for its own repository alone. The other ways each cost you something: a personal token reaches everything its owner can and ends with their account, and a GitHub App has to be registered and installed by hand. GitHub can also have an App trust a workflow with no stored key, but only for an organization's App, with a rule for each branch. A deploy key is one command, works for a person's repository as for an organization's, and reaches one repository. The price is a key that is stored, and that doesn't end: [Homebrew](security.md#homebrew) and [Scoop](security.md#scoop), in Tokens and permissions.

WinGet reads a repository too, but Microsoft's, where nobody else may push. A version gets there in a pull request from a fork, and Microsoft reviews each one. So "published" means less here than elsewhere: Cutter can say that it proposed a version, and only Microsoft can say that WinGet has it. The answer comes hours or days after your CI run has ended. A job that waited for it would hold a runner all that time, so Cutter reads the answer in the runs of your build cop, which GitHub starts on a schedule anyway. When Microsoft's check failed for a reason that may pass, the build cop runs the job of the release's run again, since that job alone has the token, and the Windows on which WinGet checks a request.

The request has to come from an account on GitHub, since GitHub lets neither a run's token nor a token limited to one repository open one in somebody else's. Your own account would do, and would be the wrong one. Whoever took its token from your project could write to every public repository that you can write to, your project first of all. An account that owns nothing but a fork has nothing to take. It is the one thing in Cutter that a person has to sign up for, and it serves all your projects.

## Release branches

A library's users choose when to upgrade. People who depend on 1.0 can't take 2.0's breaking changes just to get a fix, and may not want 1.1's additions with it either. So the fix has to ship as `1.0.1` too, even after trunk has moved on to 1.1 and beyond. This is the practice [branch for release](https://trunkbaseddevelopment.com/branch-for-release/) describes, in its late form:

- You release from trunk, and a backport policy says which older versions take fixes, and how long: by default the newest line, and for security fixes the newest line of each of the two newest major versions, until you write a policy. [Below 1.0.0](#below-100), the default is less.
- You fix the bug on trunk first, with a test, and Cutter cherry-picks the fix onto each release branch the policy keeps living once trunk releases it, cutting a version's `release/1.0` branch from its newest tag when it first takes a fix. Fixing the release branch first risks the fix never reaching trunk, and the bug coming back in the next release.
- CI runs on the release branch too, and Cutter releases `v1.0.1` from it the same way it releases from trunk. A fix whose CI fails on the branch didn't work there, and the build cop reverts it, as it reverts any commit that turns a branch red.

An application you deploy continuously doesn't need release branches: it ships the fix from trunk.

### Below 1.0.0

Before 1.0.0, a breaking release raises the middle number, so `0.11` is to `0.12` what `1.0` is to `2.0`: someone on `~> 0.11.0` gets nothing from 0.12 until they have dealt with the break. A project that breaks things often would soon have many such versions, and each one that takes fixes costs CI runs. So the default carries only what nobody should have to wait for, a security fix, and only to the newest version below trunk's. A project whose users stay longer says so in its policy, and one that doesn't want even that turns it off.

## What this costs

- Each active release branch runs CI too, so you pay for its runs alongside trunk's.

Releasing from trunk adds three more costs:

- Each commit that lands with a new entry and passes CI is released. To hold changes back, land them without entries, or behind a flag that is off, until they are ready; or set `release-without-tag` to `false`, and push tags yourself. A commit that landed and shouldn't ship can still be stopped until its run makes the tag, with a revert: [Stop a release](../how-to/stop-a-release.md).
- Each build job takes its commit from a job of Cutter's that runs in each CI run, which costs that job's runner time, and both jobs pin the same release of Cutter.
- The released commit is beside your trunk once others have pushed. `git describe` on trunk then gives an earlier release, and `git pull` doesn't fetch the tag, where `git fetch --tags` does.
- Two commits whose runs end close together may both build one version, and only the first to release publishes it. The other's changes come out in the next run, and its build was for nothing: [When two runs release at once](../reference/cut.md#when-two-runs-release-at-once).
- A run for trunk waits for any release in progress before its `release` job runs, since one release runs at a time. So does a run for any other branch your CI runs on, apart from the build cop's `bisect/` branches, because GitHub decides whether a job waits before Cutter can read your trunk's name. The job doesn't hold a runner while it waits.
