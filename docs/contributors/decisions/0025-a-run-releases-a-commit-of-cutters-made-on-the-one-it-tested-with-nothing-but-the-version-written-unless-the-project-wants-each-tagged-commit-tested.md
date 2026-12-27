---
status: accepted
date: 2026-12-27
deciders: "The project's architect, an AI agent, approved the requirements in [setdef/Cutter#259](https://github.com/setdef/Cutter/issues/259) and chose the mechanism. The maintainer accepted the requirement in [setdef/Cutter#98](https://github.com/setdef/Cutter/issues/98), that a tagged tree states its version."
---

# A run releases a commit of Cutter's, made on the one it tested with nothing but the version written, unless the project wants each tagged commit tested

## Context and Problem Statement

Someone who installs a project from its tag reads the tagged tree, and a tag can point only at a commit that exists, so that tree states its version only when a commit before the tag wrote it. A gem installed from the tag `ferro-rfd/v0.7.6` once loaded `VERSION == "0.7.5"` ([setdef/Ferro#290](https://github.com/setdef/Ferro/issues/290)). Cutter then wrote each version in a commit on the branch, and released from the CI run of that commit. Each version cost a second run, its release waited for that run, and a commit that landed meanwhile could break it or add a file that states the version (setdef/Cutter#259). Which commit does a release tag, and who writes the version into it?

## Decision Drivers

* The tagged tree states the version it is tagged as, in every version file.
* Apart from those lines, the tree is one that a passing CI run tested as a whole, with nothing in it that landed meanwhile.
* A release comes out as soon after that run as the project's work on the version allows, and doesn't wait for a later commit.
* The branch states the released version once the release is out, and its history stays linear.
* When the work on the version fails, the version isn't used up, and the build cop blames the right commit.
* Until a release is published, none of the caller's code runs with a token that can write ([The caller's repository, through the API until the record](../design/release.md#the-callers-repository-through-the-api-until-the-record)).
* A project whose CI has to test every commit it tags can keep that.

All but the sixth are requirements of setdef/Cutter#259.

## Considered Options

1. The run that tested a commit makes a version commit on it, on no branch, after the tests, and the release job tags it. The commit that records the release brings the version to the branch. A project whose build makes files to publish has a job that gives its build that commit, and one with no such files needs no change to its workflow. A setting keeps the version commit on the branch, and the run of that commit releases it.
2. Only the version commit on the branch, for every project.
3. Option 1, with the version commit merged into the branch.
4. Option 1 only for a project whose workflow asks for it, with or without files to publish.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that meets every driver. Option 2 lost because each version costs one more CI run, and its release waits for that run and for whatever lands before it. Option 3 lost because the build cop can revert a good commit after a merge, since its bisection takes each commit to contain those before it in the list, and because GitHub refuses a merge commit on a branch that [requires a linear history](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches). Option 4 lost because a project with no files to publish would pay for one more job, or for a second run with each version, though nothing has to be built.

How it works is in [What a run built](../design/release.md#what-a-run-built), [Making the cut](../design/release.md#making-the-cut), and [The release job's own cut](../design/release.md#the-release-jobs-own-cut), in the release workflow's design.

Confidence: option 1 works on GitHub with the run's token. In setdef/cutter-probe, [a run](https://github.com/setdef/cutter-probe/actions/runs/52127267294) cut a version commit on the commit it tested, built it, and released it, while a later commit landed. The later commit isn't in the release, and the record commit wrote the version on the branch. For a release with no files, [the release job of another run](https://github.com/setdef/cutter-probe/actions/runs/52138134893) made the commit itself, with the same outcome. [A third run](https://github.com/setdef/cutter-probe/actions/runs/52111584924) checked such a commit out on Linux, Windows, and macOS. Only tests against fakes show two runs that cut one version, a pre-release, and the build cop's branches. No recorded comparison measures the options against each other. What GitHub answers in a private repository wasn't checked.

### Consequences

* Good, because the run that tested a commit releases it, and no commit that lands later can hold the release up or get into it.
* Good, because the tests run once, and only what has the version in it is built again.
* Bad, for a project with no files to publish, because no CI run tests the commit that gets the tag as a whole, so a version that breaks something shows only after the release, unless the project sets the setting.
* Bad, for people who read the branch, because the released commit isn't in its history once the branch has gone on. `git describe` there gives an earlier release, and `git pull` doesn't fetch the tag.
* Bad, for the people who operate a calling project, because their build has to check out the commit it is given. A build that ignores it publishes files that state the version before, and Cutter can't tell.
* Bad, because when two runs cut one version at once, one of the two builds is for nothing.
* Bad, for Cutter's maintainers, because a release may come from either kind of commit, and every question about history has to place a commit that no branch holds.

### Confirmation

These tests fail when the code departs from the decision:

* [`test/cutter/cut_command_test.rb`](../../../test/cutter/cut_command_test.rb), when a run cuts a commit that isn't on the one it tested, or changes more than the version.
* [`test/cutter/cut_commit_judged_test.rb`](../../../test/cutter/cut_commit_judged_test.rb) and [`test/cutter/cut_release_test.rb`](../../../test/cutter/cut_release_test.rb), when a release tags a commit that holds anything else, or pushes a version commit to the branch as well.
* [`test/cutter/record_step_beside_test.rb`](../../../test/cutter/record_step_beside_test.rb) and [`test/cutter/record_step_prerelease_test.rb`](../../../test/cutter/record_step_prerelease_test.rb), when a release doesn't bring its version to the branch.
* [`test/cutter/cut_command_trial_test.rb`](../../../test/cutter/cut_command_trial_test.rb), when a trial of the build cop's isn't given a higher version.
* [`test/cutter/version_commit_test.rb`](../../../test/cutter/version_commit_test.rb), when a project with files to publish and no cut loses the version commit on its branch.
* [`test/cutter/own_cut_test.rb`](../../../test/cutter/own_cut_test.rb), when the release job doesn't make the version commit for a release with no files, and [`test/cutter/tested_commits_only_test.rb`](../../../test/cutter/tested_commits_only_test.rb), when Cutter tags a commit that no run tested in a project that forbids it.

Nothing automated checks that a caller's build checks out the commit it is given.

## More Information

What a calling project does is in [The cut workflow](../../reference/cut.md) and [`tag-tested-commits-only`](../../reference/release.md#tag-tested-commits-only). Which run releases, and with which token, is in [ADR 0024](0024-the-ci-run-that-tested-a-commit-releases-what-it-built-from-it-with-an-apps-token-only-where-github-refuses-the-runs-token.md). Revisit the decision if GitHub stops giving a run's jobs a commit that no branch holds.
